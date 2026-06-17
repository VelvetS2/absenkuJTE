import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_shadows.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../../core/utils/gps_helper.dart';
import '../../providers/state_providers.dart';

class CreateClassScreen extends ConsumerStatefulWidget {
  const CreateClassScreen({super.key});

  @override
  ConsumerState<CreateClassScreen> createState() => _CreateClassScreenState();
}

class _CreateClassScreenState extends ConsumerState<CreateClassScreen> {
  final _namaMatkulController = TextEditingController();
  final _kodeKelasController = TextEditingController();
  final _wifiIpController = TextEditingController();
  final _passwordController = TextEditingController();
  final List<_SessionInput> _sessions = [];
  bool _obscurePassword = true;
  
  int _radiusGps = 100;
  double? _latitude;
  double? _longitude;
  bool _isFetchingLocation = false;
  bool _useWifi = false;

  @override
  void initState() {
    super.initState();
    _sessions.add(
      _SessionInput(
        tanggal: DateTime.now(),
        jamMulai: const TimeOfDay(hour: 8, minute: 0),
        jamSelesai: const TimeOfDay(hour: 9, minute: 40),
      ),
    );
    _fetchCurrentLocation();
  }

  @override
  void dispose() {
    _namaMatkulController.dispose();
    _kodeKelasController.dispose();
    _wifiIpController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _formatTime24h(TimeOfDay t) {
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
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

    // Validate password
    final pwd = _passwordController.text;
    if (pwd.isNotEmpty && pwd.length != 6) {
      AppSnackbar.show(
        context,
        message: 'Password Kelas harus 6 karakter/digit',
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

    String formatTime(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    bool allSuccess = true;
    for (final s in _sessions) {
      final createdClass = await ref.read(classProvider.notifier).createClass(
        namaMatkul: _namaMatkulController.text.trim(),
        kodeKelas: kodeKelas,
        jamMulai: formatTime(s.jamMulai),
        jamSelesai: formatTime(s.jamSelesai),
        password: pwd,
        radiusGps: _radiusGps,
        latitude: _latitude!,
        longitude: _longitude!,
        wifiIp: _useWifi && _wifiIpController.text.trim().isNotEmpty ? _wifiIpController.text.trim() : null,
        useWifi: _useWifi,
        tanggal: s.tanggal,
      );
      if (createdClass == null) {
        allSuccess = false;
      }
    }

    if (mounted) {
      if (allSuccess) {
        AppSnackbar.show(
          context,
          message: 'Berhasil membuat ${_sessions.length} sesi kelas baru',
        );
        context.pop();
      } else {
        final classState = ref.read(classProvider);
        AppSnackbar.show(
          context,
          message: classState.errorMessage ?? 'Gagal membuat sesi kelas',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final classState = ref.watch(classProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Kelas Baru'),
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
              hint: 'Masukkan 6 digit password',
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
            const SizedBox(height: AppSpacing.xl),

            // Jadwal Sesi Perkuliahan Header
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
                      TimeOfDay start = const TimeOfDay(hour: 8, minute: 0);
                      TimeOfDay end = const TimeOfDay(hour: 9, minute: 40);
                      if (_sessions.isNotEmpty) {
                        nextDate = _sessions.last.tanggal.add(const Duration(days: 7));
                        start = _sessions.last.jamMulai;
                        end = _sessions.last.jamSelesai;
                      }
                      _sessions.add(
                        _SessionInput(
                          tanggal: nextDate,
                          jamMulai: start,
                          jamSelesai: end,
                        ),
                      );
                    });
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah Sesi'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    textStyle: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _sessions.length,
              separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final session = _sessions[index];
                final formattedSessionDate = DateFormat('dd MMM yyyy').format(session.tanggal);

                return Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.cardRadius,
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppShadows.card,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Sesi ${index + 1}',
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                            if (_sessions.length > 1)
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _sessions.removeAt(index);
                                  });
                                },
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Tanggal
                      Text(
                        'Tanggal Perkuliahan',
                        style: AppTypography.label.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      InkWell(
                        onTap: () async {
                          final selectedDate = await showDatePicker(
                            context: context,
                            initialDate: session.tanggal,
                            firstDate: DateTime.now().subtract(const Duration(days: 30)),
                            lastDate: DateTime.now().add(const Duration(days: 180)),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: const ColorScheme.light(
                                    primary: AppColors.primary,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (selectedDate != null) {
                            setState(() {
                              session.tanggal = selectedDate;
                            });
                          }
                        },
                        borderRadius: AppRadius.inputRadius,
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: AppRadius.inputRadius,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                formattedSessionDate,
                                style: AppTypography.bodyMedium,
                              ),
                              const Icon(Icons.calendar_month, color: AppColors.textSecondary, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Waktu Mulai & Waktu Selesai
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Waktu Mulai',
                                  style: AppTypography.label.copyWith(color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                InkWell(
                                  onTap: () async {
                                    final selectedTime = await showTimePicker(
                                      context: context,
                                      initialTime: session.jamMulai,
                                      builder: (BuildContext context, Widget? child) {
                                        return MediaQuery(
                                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (selectedTime != null) {
                                      setState(() {
                                        session.jamMulai = selectedTime;
                                      });
                                    }
                                  },
                                  borderRadius: AppRadius.inputRadius,
                                  child: Container(
                                    height: 50,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: AppColors.border),
                                      borderRadius: AppRadius.inputRadius,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      _formatTime24h(session.jamMulai),
                                      style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Waktu Selesai',
                                  style: AppTypography.label.copyWith(color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                InkWell(
                                  onTap: () async {
                                    final selectedTime = await showTimePicker(
                                      context: context,
                                      initialTime: session.jamSelesai,
                                      builder: (BuildContext context, Widget? child) {
                                        return MediaQuery(
                                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (selectedTime != null) {
                                      setState(() {
                                        session.jamSelesai = selectedTime;
                                      });
                                    }
                                  },
                                  borderRadius: AppRadius.inputRadius,
                                  child: Container(
                                    height: 50,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: AppColors.border),
                                      borderRadius: AppRadius.inputRadius,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      _formatTime24h(session.jamSelesai),
                                      style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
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
            const SizedBox(height: AppSpacing.xs),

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
          text: 'Buat Kelas',
          isLoading: classState.isLoading,
          onPressed: _handleSubmit,
        ),
      ),
    );
  }
}

class _SessionInput {
  DateTime tanggal;
  TimeOfDay jamMulai;
  TimeOfDay jamSelesai;

  _SessionInput({
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
  });
}
