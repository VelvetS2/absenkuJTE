import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_shadows.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../../core/utils/gps_helper.dart';
import '../../../core/utils/date_formatter.dart';
import '../../providers/state_providers.dart';
import '../../../data/models/class_model.dart';

class EditClassScreen extends ConsumerStatefulWidget {
  final ClassModel classModel;
  const EditClassScreen({super.key, required this.classModel});

  @override
  ConsumerState<EditClassScreen> createState() => _EditClassScreenState();
}

class _EditClassScreenState extends ConsumerState<EditClassScreen> {
  final _namaMatkulController = TextEditingController();
  final _kodeKelasController = TextEditingController();
  final _passwordController = TextEditingController();
  final _wifiIpController = TextEditingController();
  
  List<ClassModel> _sessions = [];
  final List<String> _sessionIdsToDelete = [];
  
  int _radiusGps = 100;
  bool _obscurePassword = true;
  double? _latitude;
  double? _longitude;
  bool _isFetchingLocation = false;
  bool _useWifi = false;

  @override
  void initState() {
    super.initState();
    _namaMatkulController.text = widget.classModel.namaMatkul;
    _kodeKelasController.text = widget.classModel.kodeKelas;
    _passwordController.text = widget.classModel.passwordHash;
    _wifiIpController.text = widget.classModel.wifiIp ?? '';
    _useWifi = widget.classModel.useWifi;
    
    _radiusGps = widget.classModel.radiusGps;
    _latitude = widget.classModel.latitude;
    _longitude = widget.classModel.longitude;
    
    // Load all sessions for this course
    final classState = ref.read(classProvider);
    final courseSessions = classState.classes
        .where((c) => c.kodeKelas == widget.classModel.kodeKelas)
        .toList();
    courseSessions.sort((a, b) => a.tanggal.compareTo(b.tanggal));
    _sessions = List<ClassModel>.from(courseSessions);
    
    if (_latitude == null || _longitude == null) {
      _fetchCurrentLocation();
    }
  }

  @override
  void dispose() {
    _namaMatkulController.dispose();
    _kodeKelasController.dispose();
    _passwordController.dispose();
    _wifiIpController.dispose();
    super.dispose();
  }

  Future<void> _fetchCurrentLocation() async {
    setState(() {
      _isFetchingLocation = true;
    });

    final pos = await GpsHelper.getCurrentLocation();
    
    if (mounted) {
      setState(() {
        _isFetchingLocation = false;
        if (pos != null) {
          _latitude = pos.latitude;
          _longitude = pos.longitude;
        } else {
          _latitude = -6.200000;
          _longitude = 106.816666;
        }
      });
    }
  }

  void _handleSubmit() async {
    if (_namaMatkulController.text.trim().isEmpty) {
      AppSnackbar.show(
        context,
        message: 'Nama mata kuliah tidak boleh kosong',
        isError: true,
      );
      return;
    }

    final kodeKelas = _kodeKelasController.text.trim().toUpperCase();
    if (kodeKelas.isEmpty) {
      AppSnackbar.show(
        context,
        message: 'Kode kelas tidak boleh kosong',
        isError: true,
      );
      return;
    }

    final pwd = _passwordController.text;
    if (pwd.isNotEmpty && pwd.length != 6) {
      AppSnackbar.show(
        context,
        message: 'Password kelas harus 6 karakter/digit',
        isError: true,
      );
      return;
    }

    if (_sessions.isEmpty) {
      AppSnackbar.show(
        context,
        message: 'Harus ada minimal 1 sesi kelas',
        isError: true,
      );
      return;
    }

    if (_latitude == null || _longitude == null) {
      AppSnackbar.show(
        context,
        message: 'Sedang mendapatkan lokasi GPS Anda...',
        isError: true,
      );
      await _fetchCurrentLocation();
      if (_latitude == null || _longitude == null) return;
    }

    final success = await ref.read(classProvider.notifier).updateCourseAndSessions(
      oldKodeKelas: widget.classModel.kodeKelas,
      newKodeKelas: kodeKelas,
      namaMatkul: _namaMatkulController.text.trim(),
      password: pwd,
      radiusGps: _radiusGps,
      latitude: _latitude!,
      longitude: _longitude!,
      useWifi: _useWifi,
      wifiIp: _useWifi && _wifiIpController.text.trim().isNotEmpty ? _wifiIpController.text.trim() : null,
      sessionsToSave: _sessions,
      sessionIdsToDelete: _sessionIdsToDelete,
    );

    if (mounted) {
      if (success) {
        AppSnackbar.show(
          context,
          message: 'Berhasil memperbarui kelas dan sesi',
        );
        context.pop();
      } else {
        final classState = ref.read(classProvider);
        AppSnackbar.show(
          context,
          message: classState.errorMessage ?? 'Gagal menyimpan perubahan kelas',
          isError: true,
        );
      }
    }
  }

  Widget _buildSessionCard(int index, ClassModel session) {
    final formattedDate = DateFormat('dd MMM yyyy').format(session.tanggal);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sesi ${index + 1}',
                style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              if (_sessions.length > 1)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                  onPressed: () {
                    setState(() {
                      final removed = _sessions.removeAt(index);
                      if (removed.id.isNotEmpty && !removed.id.startsWith('new_')) {
                        _sessionIdsToDelete.add(removed.id);
                      }
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // Date Button
              Expanded(
                flex: 2,
                child: InkWell(
                  onTap: () async {
                    final selectedDate = await showDatePicker(
                      context: context,
                      initialDate: session.tanggal,
                      firstDate: DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (selectedDate != null) {
                      setState(() {
                        _sessions[index] = session.copyWith(tanggal: selectedDate);
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            formattedDate,
                            style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.calendar_month, size: 14, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Start Time Button
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final initial = DateFormatter.parseTimeOfDay(session.jamMulai);
                    final selectedTime = await showTimePicker(
                      context: context,
                      initialTime: initial,
                      builder: (BuildContext context, Widget? child) {
                        return MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        );
                      },
                    );
                    if (selectedTime != null) {
                      final formatted = '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
                      setState(() {
                        _sessions[index] = session.copyWith(jamMulai: formatted);
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      DateFormatter.normalizeTime24h(session.jamMulai),
                      style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // End Time Button
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final initial = DateFormatter.parseTimeOfDay(session.jamSelesai);
                    final selectedTime = await showTimePicker(
                      context: context,
                      initialTime: initial,
                      builder: (BuildContext context, Widget? child) {
                        return MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        );
                      },
                    );
                    if (selectedTime != null) {
                      final formatted = '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
                      setState(() {
                        _sessions[index] = session.copyWith(jamSelesai: formatted);
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      DateFormatter.normalizeTime24h(session.jamSelesai),
                      style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final classState = ref.watch(classProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Kelas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          left: AppSpacing.screenPadding,
          right: AppSpacing.screenPadding,
          top: AppSpacing.lg,
          bottom: 120,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Nama Mata Kuliah
            AppTextField(
              label: 'Nama Mata Kuliah',
              controller: _namaMatkulController,
              hint: 'Contoh: Algoritma & Pemrograman',
            ),
            const SizedBox(height: AppSpacing.lg),

            // Kode Kelas
            AppTextField(
              label: 'Kode Kelas',
              controller: _kodeKelasController,
              hint: 'Contoh: IF-301 (Maksimal 10 karakter)',
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: AppSpacing.lg),

            // Password Kelas
            AppTextField(
              label: 'Password Kelas (Opsional)',
              controller: _passwordController,
              hint: 'Masukkan password',
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Toggle Gunakan Wi-Fi
            SwitchListTile(
              title: Text(
                'Wajibkan Koneksi Wi-Fi Kampus',
                style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Mahasiswa harus terhubung ke Wi-Fi kampus untuk absensi',
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
              value: _useWifi,
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
              onChanged: (val) {
                setState(() {
                  _useWifi = val;
                });
              },
            ),
            const SizedBox(height: AppSpacing.md),
            if (_useWifi) ...[
              AppTextField(
                label: 'Wi-Fi IP Subnet (Opsional)',
                controller: _wifiIpController,
                hint: 'Contoh: 192.168.1 (Gunakan IP Network Wifi)',
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // GPS Radius Slider
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.primary, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      'Radius Presensi GPS',
                      style: AppTypography.label.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                Text(
                  '${_radiusGps}m',
                  style: AppTypography.h3.copyWith(color: AppColors.primary),
                ),
              ],
            ),
            Slider(
              value: _radiusGps.toDouble(),
              min: 50,
              max: 500,
              divisions: 9,
              activeColor: AppColors.secondary,
              inactiveColor: AppColors.border,
              onChanged: (val) {
                setState(() {
                  _radiusGps = val.toInt();
                });
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Maps Placeholder
            Container(
              height: 128,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: AppRadius.cardRadius,
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: Container(
                      color: AppColors.background,
                      child: Center(
                        child: Icon(
                          Icons.map_outlined,
                          size: 48,
                          color: AppColors.textDisabled.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.secondary.withOpacity(0.15),
                      border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
                    ),
                    child: const Icon(
                      Icons.my_location,
                      color: AppColors.secondary,
                    ),
                  ),
                  if (_isFetchingLocation)
                    Container(
                      color: Colors.white70,
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _latitude != null 
                  ? 'Lokasi terdeteksi: ${_latitude!.toStringAsFixed(6)}, ${_longitude!.toStringAsFixed(6)}'
                  : 'Mendeteksi lokasi Anda saat ini...',
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
            
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            
            // Sessions Management Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Jadwal Sesi Perkuliahan (${_sessions.length})',
                  style: AppTypography.h3.copyWith(color: AppColors.primary),
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      DateTime nextDate = DateTime.now();
                      String start = '08:00';
                      String end = '09:40';
                      if (_sessions.isNotEmpty) {
                        nextDate = _sessions.last.tanggal.add(const Duration(days: 7));
                        start = _sessions.last.jamMulai;
                        end = _sessions.last.jamSelesai;
                      }
                      _sessions.add(
                        ClassModel(
                          id: 'new_${const Uuid().v4()}',
                          dosenId: widget.classModel.dosenId,
                          namaMatkul: _namaMatkulController.text.trim(),
                          kodeKelas: _kodeKelasController.text.trim().toUpperCase(),
                          tanggal: nextDate,
                          jamMulai: start,
                          jamSelesai: end,
                          passwordHash: _passwordController.text,
                        ),
                      );
                    });
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah Sesi'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            
            // Sessions List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _sessions.length,
              itemBuilder: (context, index) {
                return _buildSessionCard(index, _sessions[index]);
              },
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: AppShadows.card,
          border: const Border(top: BorderSide(color: AppColors.border)),
        ),
        child: AppButton(
          text: 'Simpan Perubahan',
          isLoading: classState.isLoading,
          onPressed: _handleSubmit,
        ),
      ),
    );
  }
}
