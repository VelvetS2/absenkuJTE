import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/class_model.dart';
import '../models/attendance_model.dart';

class FirebaseDatasource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  FirebaseDatasource(this._auth, this._firestore);

  Future<UserCredential> login(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<UserModel> getUserProfile(String userId) async {
    final doc = await _firestore.collection('profiles').doc(userId).get();
    if (!doc.exists || doc.data() == null) {
      throw Exception('User profile not found');
    }
    return UserModel.fromFirestore(doc.data()!, doc.id);
  }

  Future<ClassModel> createClass(ClassModel classData) async {
    final docRef = _firestore.collection('classes').doc();
    final data = {
      'dosen_id': classData.dosenId,
      'nama_matkul': classData.namaMatkul,
      'kode_kelas': classData.kodeKelas,
      'tanggal': Timestamp.fromDate(classData.tanggal),
      'jam_mulai': classData.jamMulai,
      'jam_selesai': classData.jamSelesai,
      'password_hash': classData.passwordHash,
      'radius_gps': classData.radiusGps,
      'latitude': classData.latitude,
      'longitude': classData.longitude,
      'status': classData.status,
      'created_at': FieldValue.serverTimestamp(),
    };
    await docRef.set(data);
    
    return classData.copyWith(id: docRef.id);
  }

  Future<List<ClassModel>> getClassesByDosen(String dosenId) async {
    final query = await _firestore
        .collection('classes')
        .where('dosen_id', isEqualTo: dosenId)
        .get();
    final list = query.docs.map((doc) => ClassModel.fromFirestore(doc.data(), doc.id)).toList();
    list.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return list;
  }

  Future<ClassModel?> getClassByCode(String code) async {
    final query = await _firestore
        .collection('classes')
        .where('kode_kelas', isEqualTo: code)
        .limit(1)
        .get();
        
    if (query.docs.isEmpty) return null;
    return ClassModel.fromFirestore(query.docs.first.data(), query.docs.first.id);
  }

  Future<ClassModel> getClassById(String classId) async {
    final doc = await _firestore.collection('classes').doc(classId).get();
    if (!doc.exists || doc.data() == null) {
      throw Exception('Class not found');
    }
    return ClassModel.fromFirestore(doc.data()!, doc.id);
  }

  Future<AttendanceModel> submitAttendance(AttendanceModel attendance) async {
    final docRef = _firestore.collection('attendances').doc();
    final data = {
      'class_id': attendance.classId,
      'mahasiswa_id': attendance.mahasiswaId,
      'latitude': attendance.latitude,
      'longitude': attendance.longitude,
      'distance_meters': attendance.distanceMeters,
      'gps_verified': attendance.gpsVerified,
      'status': attendance.status,
      'timestamp_hadir': attendance.timestampHadir != null 
          ? Timestamp.fromDate(attendance.timestampHadir!) 
          : FieldValue.serverTimestamp(),
    };
    await docRef.set(data);
    
    return attendance.copyWith(id: docRef.id);
  }

  Future<List<AttendanceModel>> getAttendancesForClass(String classId) async {
    final query = await _firestore
        .collection('attendances')
        .where('class_id', isEqualTo: classId)
        .get();
        
    return query.docs.map((doc) => AttendanceModel.fromFirestore(doc.data(), doc.id)).toList();
  }

  Future<List<AttendanceModel>> getAttendancesForMahasiswa(String mahasiswaId) async {
    final query = await _firestore
        .collection('attendances')
        .where('mahasiswa_id', isEqualTo: mahasiswaId)
        .get();
    final list = query.docs.map((doc) => AttendanceModel.fromFirestore(doc.data(), doc.id)).toList();
    list.sort((a, b) {
      final aTime = a.timestampHadir ?? DateTime(2000);
      final bTime = b.timestampHadir ?? DateTime(2000);
      return bTime.compareTo(aTime);
    });
    return list;
  }

  static Future<void> seedDummyData() async {
    try {
      final auth = FirebaseAuth.instance;
      final firestore = FirebaseFirestore.instance;

      // 1. Seed Dosen
      String dosenEmail = 'dosen@absenku.com';
      String password = 'password123';
      String? dosenUid;
      try {
        final credential = await auth.createUserWithEmailAndPassword(
          email: dosenEmail,
          password: password,
        );
        dosenUid = credential.user?.uid;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          try {
            final credential = await auth.signInWithEmailAndPassword(
              email: dosenEmail,
              password: password,
            );
            dosenUid = credential.user?.uid;
          } catch (_) {}
        }
      }

      if (dosenUid != null) {
        await firestore.collection('profiles').doc(dosenUid).set({
          'full_name': 'Dr. Ahmad Prabowo, M.T.',
          'email': dosenEmail,
          'role': 'dosen',
          'nim_nidn': 'NIDN. 0421098501',
          'prodi': 'Teknik Informatika',
          'institusi': 'Universitas Nusa Bangsa',
          'avatar_url': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
        });
      }

      // 2. Seed Mahasiswa
      String mhsEmail = 'mahasiswa@absenku.com';
      String? mhsUid;
      try {
        final credential = await auth.createUserWithEmailAndPassword(
          email: mhsEmail,
          password: password,
        );
        mhsUid = credential.user?.uid;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          try {
            final credential = await auth.signInWithEmailAndPassword(
              email: mhsEmail,
              password: password,
            );
            mhsUid = credential.user?.uid;
          } catch (_) {}
        }
      }

      if (mhsUid != null) {
        await firestore.collection('profiles').doc(mhsUid).set({
          'full_name': 'Budi Santoso',
          'email': mhsEmail,
          'role': 'mahasiswa',
          'nim_nidn': 'NPM. 2201010045',
          'prodi': 'Teknik Informatika',
          'institusi': 'Universitas Nusa Bangsa',
          'avatar_url': 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150',
        });
      }
      await auth.signOut();
      print('Dummy data seeded successfully!');
    } catch (e) {
      print('Failed to seed dummy data: $e');
    }
  }
}
