import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import '../../data/models/class_model.dart';
import '../../data/models/attendance_model.dart';
import '../../main.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/date_formatter.dart';

// --- AUTH STATE ---
class AuthState {
  final bool isLoading;
  final UserModel? user;
  final String? errorMessage;

  AuthState({
    this.isLoading = false,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isLoading,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState()) {
    _init();
  }

  Future<void> _init() async {
    if (isOfflineMode) {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('offline_user');
      if (userJson != null) {
        try {
          state = AuthState(user: UserModel.fromJson(jsonDecode(userJson)));
        } catch (_) {
          state = AuthState(user: null);
        }
      } else {
        state = AuthState(user: null);
      }
    } else {
      final currentUser = fb.FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        _fetchFirebaseProfile(currentUser.uid);
      }
    }
  }

  Future<void> _fetchFirebaseProfile(String userId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final doc = await fs.FirebaseFirestore.instance
          .collection('profiles')
          .doc(userId)
          .get();
      
      UserModel user;
      if (!doc.exists || doc.data() == null) {
        final currentUser = fb.FirebaseAuth.instance.currentUser;
        if (currentUser == null) {
          throw Exception('User profile not found and no active Firebase user');
        }
        
        final email = currentUser.email ?? '';
        final isDosen = email.startsWith('dosen') || email.contains('dosen');
        final role = isDosen ? 'dosen' : 'mahasiswa';
        
        final defaultData = {
          'full_name': isDosen ? 'Dr. Ahmad Prabowo, M.T.' : 'Budi Santoso',
          'email': email,
          'role': role,
          'nim_nidn': isDosen ? 'NIDN. 0421098501' : 'NPM. 2201010045',
          'prodi': 'Teknik Informatika',
          'institusi': 'Universitas Nusa Bangsa',
          'avatar_url': isDosen
              ? 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150'
              : 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150',
        };
        
        try {
          await fs.FirebaseFirestore.instance
              .collection('profiles')
              .doc(userId)
              .set(defaultData);
        } catch (writeError) {
          debugPrint('Failed to write default profile to Firestore: $writeError');
        }
        
        user = UserModel.fromFirestore(defaultData, userId);
      } else {
        user = UserModel.fromFirestore(doc.data()!, doc.id);
      }
      
      state = AuthState(user: user);
    } catch (e) {
      state = AuthState(errorMessage: e.toString());
    }
  }

  Future<bool> login(String email, String password, String role) async {
    final trimmedEmail = email.trim();
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (trimmedEmail.isEmpty || password.isEmpty) {
        state = AuthState(errorMessage: 'Email dan password tidak boleh kosong');
        return false;
      }
      
      final isDosen = role == 'dosen';
      final prefs = await SharedPreferences.getInstance();
      
      // Check if user was imported offline
      final importedProfilesJson = prefs.getStringList('offline_imported_profiles') ?? [];
      UserModel? foundUser;
      for (final profileJson in importedProfilesJson) {
        try {
          final user = UserModel.fromJson(jsonDecode(profileJson));
          if (user.email.toLowerCase().trim() == trimmedEmail.toLowerCase() &&
              user.role.toLowerCase() == role.toLowerCase()) {
            foundUser = user;
            break;
          }
        } catch (_) {}
      }

      final mockUser = foundUser ?? UserModel(
        id: isDosen ? 'd1' : 'm1',
        fullName: isDosen ? 'Dr. Ahmad Prabowo, M.T.' : 'Budi Santoso',
        email: trimmedEmail,
        role: role,
        nimNidn: isDosen ? 'NIDN. 0421098501' : 'NPM. 2201010045',
        prodi: 'Teknik Informatika',
        institusi: 'Universitas Nusa Bangsa',
        avatarUrl: isDosen
            ? 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150'
            : 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150',
      );
      state = AuthState(user: mockUser);
      await prefs.setString('offline_user', jsonEncode(mockUser.toJson()));
      return true;
    } else {
      try {
        final response = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: trimmedEmail,
          password: password,
        );
        if (response.user != null) {
          await _fetchFirebaseProfile(response.user!.uid);
          if (state.user != null) {
            // Verify if role matches the selected role in UI
            if (state.user!.role.toLowerCase() != role.toLowerCase()) {
              await logout();
              state = AuthState(errorMessage: 'Akun Anda tidak terdaftar sebagai ${role == 'dosen' ? 'Dosen' : 'Mahasiswa'}');
              return false;
            }
            return true;
          }
        }
        return false;
      } catch (e) {
        state = AuthState(errorMessage: e.toString());
        return false;
      }
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    required String nimNidn,
    required String prodi,
    required String institusi,
  }) async {
    final trimmedEmail = email.trim();
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      final mockUser = UserModel(
        id: role == 'dosen' ? 'd1' : 'm1',
        fullName: fullName,
        email: trimmedEmail,
        role: role,
        nimNidn: nimNidn,
        prodi: prodi,
        institusi: institusi,
        avatarUrl: role == 'dosen'
            ? 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150'
            : 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150',
      );
      state = AuthState(user: mockUser);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('offline_user', jsonEncode(mockUser.toJson()));
      return true;
    } else {
      try {
        final response = await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: trimmedEmail,
          password: password,
        );
        if (response.user != null) {
          final profileData = {
            'full_name': fullName,
            'email': trimmedEmail,
            'role': role,
            'nim_nidn': nimNidn,
            'prodi': prodi,
            'institusi': institusi,
            'avatar_url': role == 'dosen'
                ? 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150'
                : 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150',
          };
          await fs.FirebaseFirestore.instance
              .collection('profiles')
              .doc(response.user!.uid)
              .set(profileData);
              
          final user = UserModel.fromFirestore(profileData, response.user!.uid);
          state = AuthState(user: user);
          return true;
        }
        return false;
      } catch (e) {
        state = AuthState(errorMessage: e.toString());
        return false;
      }
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    if (isOfflineMode) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('offline_user');
    } else {
      try {
        await fb.FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
    state = AuthState(user: null);
  }
  
  void updateProfile(UserModel updatedUser) {
    state = state.copyWith(user: updatedUser);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier());

// --- CLASS STATE ---
class ClassState {
  final bool isLoading;
  final List<ClassModel> classes;
  final String? errorMessage;

  ClassState({
    this.isLoading = false,
    this.classes = const [],
    this.errorMessage,
  });

  ClassState copyWith({
    bool? isLoading,
    List<ClassModel>? classes,
    String? errorMessage,
  }) {
    return ClassState(
      isLoading: isLoading ?? this.isLoading,
      classes: classes ?? this.classes,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ClassNotifier extends StateNotifier<ClassState> {
  final Ref _ref;
  ClassNotifier(this._ref) : super(ClassState()) {
    _loadInitialClasses();
  }

  Future<void> _loadInitialClasses() async {
    if (isOfflineMode) {
      final prefs = await SharedPreferences.getInstance();
      final classesJson = prefs.getStringList('offline_classes');
      final now = DateTime.now();
      
      final defaultClasses = [
        ClassModel(
          id: 'c1',
          dosenId: 'd1',
          namaMatkul: 'Algoritma & Struktur Data',
          kodeKelas: 'CS-201',
          tanggal: now,
          jamMulai: '08:00',
          jamSelesai: '09:40',
          passwordHash: 'asd123',
          radiusGps: 100,
          latitude: -6.200000,
          longitude: 106.816666,
          status: 'aktif',
        ),
        ClassModel(
          id: 'c2',
          dosenId: 'd1',
          namaMatkul: 'Jaringan Komputer Lanjut',
          kodeKelas: 'NT-305',
          tanggal: now,
          jamMulai: '10:00',
          jamSelesai: '11:40',
          passwordHash: 'net456',
          radiusGps: 50,
          latitude: -6.201000,
          longitude: 106.818000,
          status: 'selesai',
        ),
        ClassModel(
          id: 'c3',
          dosenId: 'd1',
          namaMatkul: 'Kecerdasan Buatan',
          kodeKelas: 'AI-401',
          tanggal: now,
          jamMulai: '13:00',
          jamSelesai: '15:30',
          passwordHash: 'ai789',
          radiusGps: 150,
          latitude: -6.199000,
          longitude: 106.815000,
          status: 'aktif',
        ),
      ];

      if (classesJson == null) {
        state = ClassState(classes: defaultClasses);
        final initialJsonList = defaultClasses.map((c) => jsonEncode(c.toJson())).toList();
        await prefs.setStringList('offline_classes', initialJsonList);
      } else {
        final loaded = classesJson.map((s) => ClassModel.fromJson(jsonDecode(s))).toList();
        state = ClassState(classes: loaded);
      }
    }
  }

  Future<void> fetchClasses() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final user = _ref.read(authProvider).user;
    if (user == null) {
      state = state.copyWith(isLoading: false);
      return;
    }
    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      final prefs = await SharedPreferences.getInstance();
      
      // Reload from prefs first to ensure we get any newly created offline classes
      final classesJson = prefs.getStringList('offline_classes');
      List<ClassModel> allLoadedClasses = state.classes;
      if (classesJson != null) {
        allLoadedClasses = classesJson.map((s) => ClassModel.fromJson(jsonDecode(s))).toList();
      }

      if (user.role == 'dosen') {
        final filtered = allLoadedClasses.where((c) => c.dosenId == user.id).toList();
        state = ClassState(classes: filtered);
      } else {
        final enrolledIds = prefs.getStringList('offline_enrolled_class_ids') ?? [];
        final filtered = allLoadedClasses.where((c) => enrolledIds.contains(c.id) || enrolledIds.contains(c.kodeKelas)).toList();
        state = ClassState(classes: filtered);
      }
      state = state.copyWith(isLoading: false);
      return;
    }

    try {
      if (user.role == 'dosen') {
        final snapshot = await fs.FirebaseFirestore.instance
            .collection('classes')
            .where('dosen_id', isEqualTo: user.id)
            .get();
        final list = snapshot.docs
            .map((doc) => ClassModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
            .toList();
        // Sort locally by tanggal descending
        list.sort((a, b) => b.tanggal.compareTo(a.tanggal));
        state = ClassState(classes: list);
      } else {
        final enrollmentsSnapshot = await fs.FirebaseFirestore.instance
            .collection('class_enrollments')
            .where('mahasiswa_id', isEqualTo: user.id)
            .get();
            
        final enrolledCodes = enrollmentsSnapshot.docs
            .map((doc) => doc.data()['kode_kelas'] as String?)
            .where((code) => code != null && code.isNotEmpty)
            .toSet()
            .toList();

        final legacyClassIds = enrollmentsSnapshot.docs
            .map((doc) => doc.data()['class_id'] as String?)
            .where((id) => id != null && id.isNotEmpty)
            .toSet()
            .toList();

        if (enrolledCodes.isEmpty && legacyClassIds.isEmpty) {
          state = ClassState(classes: []);
        } else {
          final List<ClassModel> list = [];
          
          if (enrolledCodes.isNotEmpty) {
             for (final code in enrolledCodes) {
                 try {
                   final query = await fs.FirebaseFirestore.instance
                       .collection('classes')
                       .where('kode_kelas', isEqualTo: code)
                       .get();
                   list.addAll(query.docs.map((doc) => ClassModel.fromFirestore(doc.data(), doc.id)));
                 } catch (_) {}
             }
          }

          if (legacyClassIds.isNotEmpty) {
             for (final classId in legacyClassIds) {
               try {
                 final doc = await fs.FirebaseFirestore.instance
                     .collection('classes')
                     .doc(classId)
                     .get();
                 if (doc.exists && doc.data() != null) {
                   final cls = ClassModel.fromFirestore(doc.data()!, doc.id);
                   if (!list.any((c) => c.id == cls.id)) {
                     list.add(cls);
                   }
                 }
               } catch (_) {}
             }
          }
          list.sort((a, b) => b.tanggal.compareTo(a.tanggal));
          state = ClassState(classes: list);
        }
      }
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<ClassModel?> createClass({
    required String namaMatkul,
    required String kodeKelas,
    required String jamMulai,
    required String jamSelesai,
    required String password,
    required int radiusGps,
    required double latitude,
    required double longitude,
    String? wifiIp,
    bool useWifi = false,
    DateTime? tanggal,
  }) async {
    final user = _ref.read(authProvider).user;
    if (user == null) return null;

    state = state.copyWith(isLoading: true, errorMessage: null);

    final resolvedTanggal = tanggal ?? DateTime.now();

    final newClass = ClassModel(
      id: isOfflineMode ? const Uuid().v4() : '',
      dosenId: user.id,
      namaMatkul: namaMatkul,
      kodeKelas: kodeKelas,
      tanggal: resolvedTanggal,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      passwordHash: password,
      radiusGps: radiusGps,
      latitude: latitude,
      longitude: longitude,
      wifiIp: wifiIp,
      useWifi: useWifi,
      status: 'aktif',
    );

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      
      final prefs = await SharedPreferences.getInstance();
      final classesJson = prefs.getStringList('offline_classes');
      List<ClassModel> allOfflineClasses = [];
      if (classesJson != null) {
        allOfflineClasses = classesJson.map((s) => ClassModel.fromJson(jsonDecode(s))).toList();
      }
      allOfflineClasses.insert(0, newClass);
      
      final jsonList = allOfflineClasses.map((c) => jsonEncode(c.toJson())).toList();
      await prefs.setStringList('offline_classes', jsonList);

      final updatedList = [newClass, ...state.classes];
      state = ClassState(classes: updatedList);

      return newClass;
    }

    try {
      final data = {
        'dosen_id': user.id,
        'nama_matkul': namaMatkul,
        'kode_kelas': kodeKelas,
        'tanggal': resolvedTanggal.toIso8601String(),
        'jam_mulai': jamMulai,
        'jam_selesai': jamSelesai,
        'password_hash': password,
        'radius_gps': radiusGps,
        'latitude': latitude,
        'longitude': longitude,
        'wifi_ip': wifiIp,
        'use_wifi': useWifi,
        'status': 'aktif',
        'created_at': fs.FieldValue.serverTimestamp(),
      };

      final docRef = await fs.FirebaseFirestore.instance.collection('classes').add(data);
      final created = newClass.copyWith(id: docRef.id);
      state = ClassState(classes: [created, ...state.classes]);
      return created;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<ClassModel?> updateClass({
    required String id,
    required String namaMatkul,
    required String kodeKelas,
    required String jamMulai,
    required String jamSelesai,
    required String password,
    required int radiusGps,
    required double latitude,
    required double longitude,
    String? wifiIp,
    bool useWifi = false,
  }) async {
    final user = _ref.read(authProvider).user;
    if (user == null) return null;

    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final existingIndex = state.classes.indexWhere((c) => c.id == id);
    if (existingIndex == -1) {
       state = state.copyWith(isLoading: false, errorMessage: 'Kelas tidak ditemukan');
       return null;
    }
    
    final existingClass = state.classes[existingIndex];

    final updatedClass = existingClass.copyWith(
      namaMatkul: namaMatkul,
      kodeKelas: kodeKelas,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      passwordHash: password,
      radiusGps: radiusGps,
      latitude: latitude,
      longitude: longitude,
      wifiIp: wifiIp,
      useWifi: useWifi,
    );

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      
      final prefs = await SharedPreferences.getInstance();
      final classesJson = prefs.getStringList('offline_classes');
      List<ClassModel> allOfflineClasses = [];
      if (classesJson != null) {
        allOfflineClasses = classesJson.map((s) => ClassModel.fromJson(jsonDecode(s))).toList();
      }
      
      final globalIndex = allOfflineClasses.indexWhere((c) => c.id == id);
      if (globalIndex != -1) {
        allOfflineClasses[globalIndex] = updatedClass;
      }
      
      final jsonList = allOfflineClasses.map((c) => jsonEncode(c.toJson())).toList();
      await prefs.setStringList('offline_classes', jsonList);

      final updatedList = List<ClassModel>.from(state.classes);
      updatedList[existingIndex] = updatedClass;
      
      state = ClassState(classes: updatedList);

      return updatedClass;
    }

    try {
      final docRef = fs.FirebaseFirestore.instance.collection('classes').doc(id);
      final data = {
        'nama_matkul': updatedClass.namaMatkul,
        'kode_kelas': updatedClass.kodeKelas,
        'jam_mulai': updatedClass.jamMulai,
        'jam_selesai': updatedClass.jamSelesai,
        'password_hash': updatedClass.passwordHash,
        'radius_gps': updatedClass.radiusGps,
        'latitude': updatedClass.latitude,
        'longitude': updatedClass.longitude,
        'wifi_ip': updatedClass.wifiIp,
        'use_wifi': updatedClass.useWifi,
      };
      await docRef.update(data);

      final updatedList = List<ClassModel>.from(state.classes);
      updatedList[existingIndex] = updatedClass;
      state = ClassState(classes: updatedList);
      
      return updatedClass;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<String?> joinClass(String code, String password) async {
    final user = _ref.read(authProvider).user;
    if (user == null) return null;

    state = state.copyWith(isLoading: true, errorMessage: null);

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      try {
        // Load all classes from SharedPreferences to search
        final prefs = await SharedPreferences.getInstance();
        final classesJson = prefs.getStringList('offline_classes');
        List<ClassModel> allLoaded = state.classes;
        if (classesJson != null) {
          allLoaded = classesJson.map((s) => ClassModel.fromJson(jsonDecode(s))).toList();
        }

        final matchingClassIndex = allLoaded.indexWhere(
          (c) => c.kodeKelas.toLowerCase() == code.toLowerCase(),
        );

        if (matchingClassIndex == -1) {
          state = state.copyWith(isLoading: false, errorMessage: 'Kelas dengan kode tersebut tidak ditemukan');
          return null;
        }

        final matchingClass = allLoaded[matchingClassIndex];

        if (matchingClass.passwordHash.isNotEmpty && matchingClass.passwordHash != password) {
          state = state.copyWith(isLoading: false, errorMessage: 'Password kelas salah');
          return null;
        }

        // Persist student enrollment
        final enrolled = prefs.getStringList('offline_enrolled_class_ids') ?? [];
        if (!enrolled.contains(matchingClass.kodeKelas)) {
          enrolled.add(matchingClass.kodeKelas);
          await prefs.setStringList('offline_enrolled_class_ids', enrolled);
        }

        // Load enrolled classes to local state
        final enrolledClasses = allLoaded.where((c) => enrolled.contains(c.id) || enrolled.contains(c.kodeKelas)).toList();
        state = ClassState(classes: enrolledClasses);

        state = state.copyWith(isLoading: false);
        return matchingClass.id;
      } catch (e) {
        state = state.copyWith(isLoading: false, errorMessage: e.toString());
        return null;
      }
    }

    try {
      final snapshot = await fs.FirebaseFirestore.instance
          .collection('classes')
          .where('kode_kelas', isEqualTo: code)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        state = state.copyWith(isLoading: false, errorMessage: 'Kelas tidak ditemukan');
        return null;
      }

      final doc = snapshot.docs.first;
      final cls = ClassModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      if (cls.passwordHash.isNotEmpty) {
        if (password.isEmpty) {
          state = state.copyWith(isLoading: false, errorMessage: 'Kelas ini memerlukan password');
          return null;
        }
        if (cls.passwordHash != password) {
          state = state.copyWith(isLoading: false, errorMessage: 'Password kelas salah');
          return null;
        }
      }

      // Persist student enrollment in Firestore
      final enrollmentRef = fs.FirebaseFirestore.instance
          .collection('class_enrollments')
          .doc('${cls.kodeKelas}_${user.id}');
      await enrollmentRef.set({
        'kode_kelas': cls.kodeKelas,
        'class_id': cls.id,
        'mahasiswa_id': user.id,
        'joined_at': fs.FieldValue.serverTimestamp(),
      });

      // Fetch all sessions for this course/class code to update the local state fully
      final allSessionsSnapshot = await fs.FirebaseFirestore.instance
          .collection('classes')
          .where('kode_kelas', isEqualTo: cls.kodeKelas)
          .get();
      
      final allSessions = allSessionsSnapshot.docs
          .map((doc) => ClassModel.fromFirestore(doc.data(), doc.id))
          .toList();

      final currentClasses = List<ClassModel>.from(state.classes);
      for (final session in allSessions) {
        final idx = currentClasses.indexWhere((c) => c.id == session.id);
        if (idx != -1) {
          currentClasses[idx] = session;
        } else {
          currentClasses.add(session);
        }
      }
      state = ClassState(classes: currentClasses);

      state = state.copyWith(isLoading: false);
      return cls.id;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<void> endClass(String classId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final prefs = await SharedPreferences.getInstance();
      final classesJson = prefs.getStringList('offline_classes');
      List<ClassModel> allOfflineClasses = [];
      if (classesJson != null) {
        allOfflineClasses = classesJson.map((s) => ClassModel.fromJson(jsonDecode(s))).toList();
      }
      
      final globalIndex = allOfflineClasses.indexWhere((c) => c.id == classId);
      if (globalIndex != -1) {
        allOfflineClasses[globalIndex] = allOfflineClasses[globalIndex].copyWith(status: 'selesai');
      }
      
      final jsonList = allOfflineClasses.map((c) => jsonEncode(c.toJson())).toList();
      await prefs.setStringList('offline_classes', jsonList);

      final updatedList = state.classes.map((c) {
        if (c.id == classId) {
          return c.copyWith(status: 'selesai');
        }
        return c;
      }).toList();
      state = ClassState(classes: updatedList);
      return;
    }

    try {
      await fs.FirebaseFirestore.instance
          .collection('classes')
          .doc(classId)
          .update({'status': 'selesai'});
      
      final updatedList = state.classes.map((c) {
        if (c.id == classId) {
          return c.copyWith(status: 'selesai');
        }
        return c;
      }).toList();
      state = ClassState(classes: updatedList);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<bool> leaveClass(String kodeKelas) async {
    final user = _ref.read(authProvider).user;
    if (user == null) return false;

    state = state.copyWith(isLoading: true, errorMessage: null);

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      final prefs = await SharedPreferences.getInstance();
      final enrolled = prefs.getStringList('offline_enrolled_class_ids') ?? [];
      
      if (enrolled.contains(kodeKelas)) {
        enrolled.remove(kodeKelas);
        await prefs.setStringList('offline_enrolled_class_ids', enrolled);
      }
      
      final updatedList = state.classes.where((c) => c.kodeKelas != kodeKelas).toList();
      state = ClassState(classes: updatedList);
      return true;
    }

    try {
      final enrollmentDocId = '${kodeKelas}_${user.id}';
      await fs.FirebaseFirestore.instance
          .collection('class_enrollments')
          .doc(enrollmentDocId)
          .delete();

      final courseClasses = state.classes.where((c) => c.kodeKelas == kodeKelas).toList();
      for (final c in courseClasses) {
        final attendanceQuery = await fs.FirebaseFirestore.instance
            .collection('attendances')
            .where('class_id', isEqualTo: c.id)
            .where('mahasiswa_id', isEqualTo: user.id)
            .get();
        for (final doc in attendanceQuery.docs) {
          await doc.reference.delete();
        }
      }

      final updatedList = state.classes.where((c) => c.kodeKelas != kodeKelas).toList();
      state = ClassState(classes: updatedList);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteClassSession(String classId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      final prefs = await SharedPreferences.getInstance();
      final classesJson = prefs.getStringList('offline_classes');
      if (classesJson != null) {
        final list = classesJson.map((s) => ClassModel.fromJson(jsonDecode(s))).toList();
        list.removeWhere((c) => c.id == classId);
        final jsonList = list.map((c) => jsonEncode(c.toJson())).toList();
        await prefs.setStringList('offline_classes', jsonList);
      }

      final updatedList = state.classes.where((c) => c.id != classId).toList();
      state = ClassState(classes: updatedList);
      return true;
    }

    try {
      await fs.FirebaseFirestore.instance
          .collection('classes')
          .doc(classId)
          .delete();

      final attendancesQuery = await fs.FirebaseFirestore.instance
          .collection('attendances')
          .where('class_id', isEqualTo: classId)
          .get();
      for (final doc in attendancesQuery.docs) {
        await doc.reference.delete();
      }

      final updatedList = state.classes.where((c) => c.id != classId).toList();
      state = ClassState(classes: updatedList);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteCourse(String kodeKelas) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      final prefs = await SharedPreferences.getInstance();
      
      final enrolled = prefs.getStringList('offline_enrolled_class_ids') ?? [];
      enrolled.remove(kodeKelas);
      await prefs.setStringList('offline_enrolled_class_ids', enrolled);

      final classesJson = prefs.getStringList('offline_classes');
      if (classesJson != null) {
        final list = classesJson.map((s) => ClassModel.fromJson(jsonDecode(s))).toList();
        list.removeWhere((c) => c.kodeKelas == kodeKelas);
        final jsonList = list.map((c) => jsonEncode(c.toJson())).toList();
        await prefs.setStringList('offline_classes', jsonList);
      }

      final updatedList = state.classes.where((c) => c.kodeKelas != kodeKelas).toList();
      state = ClassState(classes: updatedList);
      return true;
    }

    try {
      final classesQuery = await fs.FirebaseFirestore.instance
          .collection('classes')
          .where('kode_kelas', isEqualTo: kodeKelas)
          .get();

      for (final doc in classesQuery.docs) {
        final classId = doc.id;
        await doc.reference.delete();
        
        final attendancesQuery = await fs.FirebaseFirestore.instance
            .collection('attendances')
            .where('class_id', isEqualTo: classId)
            .get();
        for (final attDoc in attendancesQuery.docs) {
          await attDoc.reference.delete();
        }
      }

      final enrollmentsQuery = await fs.FirebaseFirestore.instance
          .collection('class_enrollments')
          .where('kode_kelas', isEqualTo: kodeKelas)
          .get();
      for (final doc in enrollmentsQuery.docs) {
        await doc.reference.delete();
      }

      final updatedList = state.classes.where((c) => c.kodeKelas != kodeKelas).toList();
      state = ClassState(classes: updatedList);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateCourseAndSessions({
    required String oldKodeKelas,
    required String newKodeKelas,
    required String namaMatkul,
    required String password,
    required int radiusGps,
    required double latitude,
    required double longitude,
    required bool useWifi,
    String? wifiIp,
    required List<ClassModel> sessionsToSave,
    required List<String> sessionIdsToDelete,
  }) async {
    final user = _ref.read(authProvider).user;
    if (user == null) return false;

    state = state.copyWith(isLoading: true, errorMessage: null);

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      final prefs = await SharedPreferences.getInstance();
      
      final classesJson = prefs.getStringList('offline_classes');
      List<ClassModel> allLoaded = [];
      if (classesJson != null) {
        allLoaded = classesJson.map((s) => ClassModel.fromJson(jsonDecode(s))).toList();
      }

      allLoaded.removeWhere((c) => sessionIdsToDelete.contains(c.id));

      final List<ClassModel> updatedSavedSessions = [];
      for (final s in sessionsToSave) {
        final isNew = s.id.isEmpty || s.id.startsWith('new_');
        final resolvedId = isNew ? const Uuid().v4() : s.id;
        
        final resolvedSession = ClassModel(
          id: resolvedId,
          dosenId: user.id,
          namaMatkul: namaMatkul,
          kodeKelas: newKodeKelas,
          tanggal: s.tanggal,
          jamMulai: s.jamMulai,
          jamSelesai: s.jamSelesai,
          passwordHash: password,
          radiusGps: radiusGps,
          latitude: latitude,
          longitude: longitude,
          useWifi: useWifi,
          wifiIp: wifiIp,
          status: s.status.isEmpty ? 'aktif' : s.status,
        );
        
        updatedSavedSessions.add(resolvedSession);
      }

      final savedIds = updatedSavedSessions.map((u) => u.id).toSet();
      allLoaded.removeWhere((c) => savedIds.contains(c.id));
      allLoaded.addAll(updatedSavedSessions);

      final jsonList = allLoaded.map((c) => jsonEncode(c.toJson())).toList();
      await prefs.setStringList('offline_classes', jsonList);

      await fetchClasses();
      return true;
    }

    try {
      for (final id in sessionIdsToDelete) {
        if (id.isNotEmpty && !id.startsWith('new_')) {
          await fs.FirebaseFirestore.instance.collection('classes').doc(id).delete();
          final atts = await fs.FirebaseFirestore.instance
              .collection('attendances')
              .where('class_id', isEqualTo: id)
              .get();
          for (final doc in atts.docs) {
            await doc.reference.delete();
          }
        }
      }

      for (final s in sessionsToSave) {
        final isNew = s.id.isEmpty || s.id.startsWith('new_');
        
        final data = {
          'dosen_id': user.id,
          'nama_matkul': namaMatkul,
          'kode_kelas': newKodeKelas,
          'tanggal': s.tanggal.toIso8601String(),
          'jam_mulai': s.jamMulai,
          'jam_selesai': s.jamSelesai,
          'password_hash': password,
          'radius_gps': radiusGps,
          'latitude': latitude,
          'longitude': longitude,
          'use_wifi': useWifi,
          'wifi_ip': wifiIp,
          'status': s.status.isEmpty ? 'aktif' : s.status,
        };

        if (isNew) {
          await fs.FirebaseFirestore.instance.collection('classes').add(data);
        } else {
          await fs.FirebaseFirestore.instance.collection('classes').doc(s.id).update(data);
        }
      }

      if (oldKodeKelas != newKodeKelas) {
        final enrollments = await fs.FirebaseFirestore.instance
            .collection('class_enrollments')
            .where('kode_kelas', isEqualTo: oldKodeKelas)
            .get();
        for (final doc in enrollments.docs) {
          final data = doc.data();
          final mhsId = data['mahasiswa_id'];
          await doc.reference.delete();
          await fs.FirebaseFirestore.instance
              .collection('class_enrollments')
              .doc('${newKodeKelas}_$mhsId')
              .set({
                'kode_kelas': newKodeKelas,
                'class_id': data['class_id'],
                'mahasiswa_id': mhsId,
                'joined_at': data['joined_at'] ?? fs.FieldValue.serverTimestamp(),
              });
        }
      }

      await fetchClasses();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }
}

final classProvider = StateNotifierProvider<ClassNotifier, ClassState>((ref) => ClassNotifier(ref));

class AttendanceState {
  final bool isLoading;
  final List<AttendanceModel> attendances;
  final Map<String, UserModel> studentProfiles;
  final Map<String, double> attendanceRates;
  final String? errorMessage;

  AttendanceState({
    this.isLoading = false,
    this.attendances = const [],
    this.studentProfiles = const {},
    this.attendanceRates = const {},
    this.errorMessage,
  });

  AttendanceState copyWith({
    bool? isLoading,
    List<AttendanceModel>? attendances,
    Map<String, UserModel>? studentProfiles,
    Map<String, double>? attendanceRates,
    String? errorMessage,
  }) {
    return AttendanceState(
      isLoading: isLoading ?? this.isLoading,
      attendances: attendances ?? this.attendances,
      studentProfiles: studentProfiles ?? this.studentProfiles,
      attendanceRates: attendanceRates ?? this.attendanceRates,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AttendanceNotifier extends StateNotifier<AttendanceState> {
  final Ref _ref;
  AttendanceNotifier(this._ref) : super(AttendanceState()) {
    _loadInitialAttendances();
  }

  Future<void> _loadInitialAttendances() async {
    if (isOfflineMode) {
      final prefs = await SharedPreferences.getInstance();
      final attendancesJson = prefs.getStringList('offline_attendances');
      if (attendancesJson == null) {
        final initial = [
          AttendanceModel(
            id: 'a1',
            classId: 'c2',
            mahasiswaId: 'm1',
            timestampHadir: DateTime.now().subtract(const Duration(days: 1)),
            latitude: -6.201000,
            longitude: 106.818000,
            distanceMeters: 12,
            gpsVerified: true,
            status: 'hadir',
          ),
        ];
        state = AttendanceState(attendances: initial);
        final jsonList = initial.map((a) => jsonEncode(a.toJson())).toList();
        await prefs.setStringList('offline_attendances', jsonList);
      } else {
        final loaded = attendancesJson.map((s) => AttendanceModel.fromJson(jsonDecode(s))).toList();
        state = AttendanceState(attendances: loaded);
      }
    }
  }

  Future<void> fetchAttendancesForClass(String classId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final Map<String, UserModel> mockProfiles = {
      'm1': const UserModel(
        id: 'm1',
        fullName: 'Budi Santoso',
        email: 'budi@kampus.ac.id',
        role: 'mahasiswa',
        nimNidn: '2201010045',
        prodi: 'Teknik Informatika',
        institusi: 'Universitas Nusa Bangsa',
      ),
      'm2': const UserModel(
        id: 'm2',
        fullName: 'Siti Rahma',
        email: 'siti@kampus.ac.id',
        role: 'mahasiswa',
        nimNidn: '2201010082',
        prodi: 'Teknik Informatika',
        institusi: 'Universitas Nusa Bangsa',
      ),
      'm3': const UserModel(
        id: 'm3',
        fullName: 'Adi Wijaya',
        email: 'adi@kampus.ac.id',
        role: 'mahasiswa',
        nimNidn: '2201010012',
        prodi: 'Teknik Informatika',
        institusi: 'Universitas Nusa Bangsa',
      ),
    };

    final classState = _ref.read(classProvider);
    final currentClsIndex = classState.classes.indexWhere((c) => c.id == classId);
    final ClassModel? currentCls = currentClsIndex != -1 ? classState.classes[currentClsIndex] : null;

    final List<ClassModel> courseClasses = currentCls != null
        ? classState.classes.where((c) => c.namaMatkul == currentCls.namaMatkul && c.kodeKelas == currentCls.kodeKelas).toList()
        : [];
    final List<String> courseClassIds = courseClasses.map((c) => c.id).toList();

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      final prefs = await SharedPreferences.getInstance();
      
      // Load actual offline attendances
      final attendancesJson = prefs.getStringList('offline_attendances');
      List<AttendanceModel> allAttendances = [];
      if (attendancesJson != null) {
        allAttendances = attendancesJson.map((s) => AttendanceModel.fromJson(jsonDecode(s))).toList();
      }
      final filteredAttendances = allAttendances.where((a) => a.classId == classId).toList();

      // Check offline enrollments. Standard is m1, m2, m3. If m1 has actually enrolled, we keep it.
      // If we are logged in as m1, m1 will be in offline_enrolled_class_ids.
      final List<String> enrolledIds = ['m1', 'm2', 'm3'];
      
      // Dynamically load any offline user who registered
      final offlineUserJson = prefs.getString('offline_user');
      if (offlineUserJson != null) {
        final offlineUser = UserModel.fromJson(jsonDecode(offlineUserJson));
        if (offlineUser.role == 'mahasiswa') {
          mockProfiles[offlineUser.id] = offlineUser;
          if (!enrolledIds.contains(offlineUser.id)) {
            enrolledIds.add(offlineUser.id);
          }
        }
      }

      // Load all offline imported student profiles
      final importedProfilesJson = prefs.getStringList('offline_imported_profiles') ?? [];
      for (final profileJson in importedProfilesJson) {
        try {
          final importedUser = UserModel.fromJson(jsonDecode(profileJson));
          if (importedUser.role == 'mahasiswa') {
            mockProfiles[importedUser.id] = importedUser;
            if (!enrolledIds.contains(importedUser.id)) {
              enrolledIds.add(importedUser.id);
            }
          }
        } catch (_) {}
      }

      final List<AttendanceModel> finalRoster = [];
      for (final studentId in enrolledIds) {
        final existing = filteredAttendances.firstWhere(
          (a) => a.mahasiswaId == studentId,
          orElse: () => AttendanceModel(
            id: 'mock-$studentId-$classId',
            classId: classId,
            mahasiswaId: studentId,
            timestampHadir: null,
            latitude: 0,
            longitude: 0,
            distanceMeters: 0,
            gpsVerified: false,
            status: 'tidak_hadir',
          ),
        );
        finalRoster.add(existing);
      }

      final Map<String, double> rates = {};
      for (final studentId in enrolledIds) {
        final attendedSessions = allAttendances.where((a) => a.mahasiswaId == studentId && courseClassIds.contains(a.classId) && a.status == 'hadir').length;
        rates[studentId] = courseClasses.isNotEmpty ? (attendedSessions / courseClasses.length) * 100 : 0.0;
      }

      state = AttendanceState(
        attendances: finalRoster,
        studentProfiles: mockProfiles,
        attendanceRates: rates,
      );
      return;
    }

    try {
      // 1. Fetch all enrollments for this class
      final enrollmentsSnapshot = await fs.FirebaseFirestore.instance
          .collection('class_enrollments')
          .where('class_id', isEqualTo: classId)
          .get();
      
      final enrolledStudentIds = enrollmentsSnapshot.docs
          .map((doc) => doc.data()['mahasiswa_id'] as String)
          .toSet()
          .toList();
      
      // 2. Fetch all actual attendances for this class
      final attendancesSnapshot = await fs.FirebaseFirestore.instance
          .collection('attendances')
          .where('class_id', isEqualTo: classId)
          .get();
          
      final attendancesList = attendancesSnapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      // 3. Fetch user profile for each enrolled student
      final Map<String, UserModel> profiles = {};
      for (final studentId in enrolledStudentIds) {
        try {
          final profileDoc = await fs.FirebaseFirestore.instance
              .collection('profiles')
              .doc(studentId)
              .get();
          if (profileDoc.exists && profileDoc.data() != null) {
            profiles[studentId] = UserModel.fromFirestore(profileDoc.data()!, studentId);
          } else {
            profiles[studentId] = UserModel(
              id: studentId,
              fullName: 'Mahasiswa $studentId',
              email: 'mhs@kampus.ac.id',
              role: 'mahasiswa',
              nimNidn: '-',
              prodi: 'Teknik Informatika',
              institusi: 'Universitas Nusa Bangsa',
            );
          }
        } catch (_) {
          profiles[studentId] = UserModel(
            id: studentId,
            fullName: 'Mahasiswa $studentId',
            email: 'mhs@kampus.ac.id',
            role: 'mahasiswa',
            nimNidn: '-',
            prodi: 'Teknik Informatika',
            institusi: 'Universitas Nusa Bangsa',
          );
        }
      }

      // 4. Combine enrolled students with attendance records
      final List<AttendanceModel> finalRoster = [];
      for (final studentId in enrolledStudentIds) {
        final existingAttendance = attendancesList.firstWhere(
          (a) => a.mahasiswaId == studentId,
          orElse: () => AttendanceModel(
            id: 'roster-$studentId-$classId',
            classId: classId,
            mahasiswaId: studentId,
            timestampHadir: null,
            latitude: 0,
            longitude: 0,
            distanceMeters: 0,
            gpsVerified: false,
            status: 'tidak_hadir',
          ),
        );
        finalRoster.add(existingAttendance);
      }

      // 5. Fetch all attendances for all classes of this course to calculate rates
      final List<AttendanceModel> allCourseAttendances = [];
      for (final cId in courseClassIds) {
        final attSnap = await fs.FirebaseFirestore.instance
            .collection('attendances')
            .where('class_id', isEqualTo: cId)
            .get();
        allCourseAttendances.addAll(attSnap.docs.map((doc) => AttendanceModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id)));
      }

      final Map<String, double> rates = {};
      for (final studentId in enrolledStudentIds) {
        final attendedSessions = allCourseAttendances.where((a) => a.mahasiswaId == studentId && a.status == 'hadir').length;
        rates[studentId] = courseClasses.isNotEmpty ? (attendedSessions / courseClasses.length) * 100 : 0.0;
      }

      state = AttendanceState(
        attendances: finalRoster,
        studentProfiles: profiles,
        attendanceRates: rates,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> fetchAttendancesForMahasiswa() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final user = _ref.read(authProvider).user;
    if (user == null) {
      state = state.copyWith(isLoading: false);
      return;
    }

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      final prefs = await SharedPreferences.getInstance();
      final attendancesJson = prefs.getStringList('offline_attendances');
      List<AttendanceModel> allAttendances = state.attendances;
      if (attendancesJson != null) {
        allAttendances = attendancesJson.map((s) => AttendanceModel.fromJson(jsonDecode(s))).toList();
      }
      final filtered = allAttendances.where((a) => a.mahasiswaId == user.id).toList();
      state = AttendanceState(attendances: filtered);
      return;
    }

    try {
      final snapshot = await fs.FirebaseFirestore.instance
          .collection('attendances')
          .where('mahasiswa_id', isEqualTo: user.id)
          .get();

      final list = snapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
      // Sort locally by timestamp descending
      list.sort((a, b) {
        final aTime = a.timestampHadir ?? DateTime(2000);
        final bTime = b.timestampHadir ?? DateTime(2000);
        return bTime.compareTo(aTime);
      });
      state = AttendanceState(attendances: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<bool> submitAttendance({
    required String classId,
    required double latitude,
    required double longitude,
    required int distanceMeters,
    required bool gpsVerified,
  }) async {
    final user = _ref.read(authProvider).user;
    if (user == null) return false;

    state = state.copyWith(isLoading: true, errorMessage: null);

    // Validate class time
    final classState = _ref.read(classProvider);
    final clsIndex = classState.classes.indexWhere((c) => c.id == classId);
    if (clsIndex != -1) {
      final cls = classState.classes[clsIndex];
      final now = DateTime.now();
      final startParts = DateFormatter.normalizeTime24h(cls.jamMulai).split(':');
      final endParts = DateFormatter.normalizeTime24h(cls.jamSelesai).split(':');
      if (startParts.length == 2 && endParts.length == 2) {
        final startHour = int.tryParse(startParts[0]) ?? 0;
        final startMinute = int.tryParse(startParts[1]) ?? 0;
        final endHour = int.tryParse(endParts[0]) ?? 0;
        final endMinute = int.tryParse(endParts[1]) ?? 0;

        final startDateTime = DateTime(
          cls.tanggal.year,
          cls.tanggal.month,
          cls.tanggal.day,
          startHour,
          startMinute,
        );
        
        final endDateTime = DateTime(
          cls.tanggal.year,
          cls.tanggal.month,
          cls.tanggal.day,
          endHour,
          endMinute,
        );

        if (now.isBefore(startDateTime)) {
          state = state.copyWith(isLoading: false, errorMessage: 'Absensi belum dibuka. Kelas dimulai jam ${DateFormatter.normalizeTime24h(cls.jamMulai)}');
          return false;
        }
        if (now.isAfter(endDateTime)) {
          state = state.copyWith(isLoading: false, errorMessage: 'Absensi sudah ditutup. Kelas selesai jam ${DateFormatter.normalizeTime24h(cls.jamSelesai)}');
          return false;
        }
      }
    }

    if (isOfflineMode) {
      final alreadyExists = state.attendances.any((a) => a.classId == classId && a.mahasiswaId == user.id);
      if (alreadyExists) {
        state = state.copyWith(isLoading: false, errorMessage: 'Anda sudah melakukan absensi di kelas ini');
        return false;
      }
    } else {
      try {
        final existingQuery = await fs.FirebaseFirestore.instance
            .collection('attendances')
            .where('class_id', isEqualTo: classId)
            .where('mahasiswa_id', isEqualTo: user.id)
            .limit(1)
            .get();
        if (existingQuery.docs.isNotEmpty) {
          state = state.copyWith(isLoading: false, errorMessage: 'Anda sudah melakukan absensi di kelas ini');
          return false;
        }
      } catch (e) {
        state = state.copyWith(isLoading: false, errorMessage: 'Gagal memvalidasi absensi: $e');
        return false;
      }
    }

    final newAttendance = AttendanceModel(
      id: isOfflineMode ? const Uuid().v4() : '',
      classId: classId,
      mahasiswaId: user.id,
      timestampHadir: DateTime.now(),
      latitude: latitude,
      longitude: longitude,
      distanceMeters: distanceMeters,
      gpsVerified: gpsVerified,
      status: 'hadir',
    );

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      final updatedList = [newAttendance, ...state.attendances];
      state = AttendanceState(attendances: updatedList);

      // Persist offline attendances
      final prefs = await SharedPreferences.getInstance();
      final jsonList = updatedList.map((a) => jsonEncode(a.toJson())).toList();
      await prefs.setStringList('offline_attendances', jsonList);

      return true;
    }

    try {
      final docRef = fs.FirebaseFirestore.instance.collection('attendances').doc();
      final data = {
        'class_id': newAttendance.classId,
        'mahasiswa_id': newAttendance.mahasiswaId,
        'latitude': newAttendance.latitude,
        'longitude': newAttendance.longitude,
        'distance_meters': newAttendance.distanceMeters,
        'gps_verified': newAttendance.gpsVerified,
        'status': newAttendance.status,
        'timestamp_hadir': fs.FieldValue.serverTimestamp(),
      };
      await docRef.set(data);

      final created = newAttendance.copyWith(id: docRef.id, timestampHadir: DateTime.now());
      state = AttendanceState(attendances: [created, ...state.attendances]);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> fetchStudentsForCourse(String kodeKelas) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    if (isOfflineMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      final Map<String, UserModel> mockProfiles = {
        'm1': const UserModel(
          id: 'm1',
          fullName: 'Budi Santoso',
          email: 'budi@kampus.ac.id',
          role: 'mahasiswa',
          nimNidn: '2201010045',
          prodi: 'Teknik Informatika',
          institusi: 'Universitas Nusa Bangsa',
        ),
      };
      state = state.copyWith(studentProfiles: mockProfiles, isLoading: false);
      return;
    }

    try {
      final enrollmentsSnapshot = await fs.FirebaseFirestore.instance
          .collection('class_enrollments')
          .where('kode_kelas', isEqualTo: kodeKelas)
          .get();
      
      final enrolledStudentIds = enrollmentsSnapshot.docs
          .map((doc) => doc.data()['mahasiswa_id'] as String)
          .toSet()
          .toList();

      final Map<String, UserModel> profiles = {};
      for (final studentId in enrolledStudentIds) {
        try {
          final profileDoc = await fs.FirebaseFirestore.instance
              .collection('profiles')
              .doc(studentId)
              .get();
          if (profileDoc.exists && profileDoc.data() != null) {
            profiles[studentId] = UserModel.fromFirestore(profileDoc.data()!, studentId);
          } else {
            profiles[studentId] = UserModel(
              id: studentId,
              fullName: 'Mahasiswa $studentId',
              email: 'mhs@kampus.ac.id',
              role: 'mahasiswa',
              nimNidn: '-',
              prodi: '-',
              institusi: '-',
            );
          }
        } catch (_) {}
      }

      state = state.copyWith(
        studentProfiles: profiles,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final attendanceProvider = StateNotifierProvider<AttendanceNotifier, AttendanceState>((ref) => AttendanceNotifier(ref));
