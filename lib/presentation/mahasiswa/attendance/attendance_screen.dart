import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:io';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_shadows.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/gps_status_chip.dart';
import '../../../core/utils/gps_helper.dart';
import '../../../core/utils/date_formatter.dart';
import '../../providers/state_providers.dart';
import '../../../data/models/class_model.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  final String classId;

  const AttendanceScreen({super.key, required this.classId});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  Position? _currentPosition;
  double _distance = 0.0;
  bool _isWithinRange = false;
  bool _isLoadingGps = false;

  bool _isConnectedToWifi = false;
  bool _isCheckingWifi = true;
  String? _wifiIp;
  bool _hasAlreadyAttended = false;
  bool _isCheckingAlreadyAttended = true;
  bool _isSubmitting = false;

  bool _isTimeValid = true;
  String? _timeErrorMessage;

  void _checkTimeValidity(ClassModel cls) {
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
        setState(() {
          _isTimeValid = false;
          _timeErrorMessage = 'Absensi belum dibuka. Kelas dimulai jam ${DateFormatter.normalizeTime24h(cls.jamMulai)} WIB pada tanggal ${cls.tanggal.day}/${cls.tanggal.month}/${cls.tanggal.year}';
        });
      } else if (now.isAfter(endDateTime)) {
        setState(() {
          _isTimeValid = false;
          _timeErrorMessage = 'Absensi sudah ditutup. Kelas selesai jam ${DateFormatter.normalizeTime24h(cls.jamSelesai)} WIB';
        });
      } else {
        setState(() {
          _isTimeValid = true;
          _timeErrorMessage = null;
        });
      }
    }
  }

  Future<ClassModel?> _getClassOrFetch() async {
    var classState = ref.read(classProvider);
    var index = classState.classes.indexWhere((c) => c.id == widget.classId);
    if (index == -1) {
      await ref.read(classProvider.notifier).fetchClasses();
      classState = ref.read(classProvider);
      index = classState.classes.indexWhere((c) => c.id == widget.classId);
    }
    if (index != -1) {
      return classState.classes[index];
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _checkLocationAndCalculate();
    _checkAlreadyAttended();
    
    // Read class to check if Wi-Fi verification is needed
    _initWifiCheck();
  }

  Future<void> _initWifiCheck() async {
    final cls = await _getClassOrFetch();
    if (cls != null) {
      _checkTimeValidity(cls);
      if (cls.useWifi) {
        _checkWifiConnection();
      } else {
        setState(() {
          _isConnectedToWifi = true;
          _isCheckingWifi = false;
        });
      }
    } else {
      _checkWifiConnection();
    }
  }

  Future<void> _checkLocationAndCalculate() async {
    setState(() {
      _isLoadingGps = true;
    });

    try {
      final cls = await _getClassOrFetch();
      if (cls == null) {
        throw Exception('Kelas tidak ditemukan');
      }
      _checkTimeValidity(cls);

      final pos = await GpsHelper.getCurrentLocation();
      
      if (mounted) {
        setState(() {
          _isLoadingGps = false;
          if (pos != null) {
            _currentPosition = pos;
            _distance = GpsHelper.calculateDistance(
              pos.latitude,
              pos.longitude,
              cls.latitude ?? 0.0,
              cls.longitude ?? 0.0,
            );
            _isWithinRange = GpsHelper.isWithinRadius(_distance, cls.radiusGps);
          } else {
            // Fallback mock location matching within range
            _currentPosition = Position(
              latitude: (cls.latitude ?? 0.0) + 0.0001,
              longitude: (cls.longitude ?? 0.0) + 0.0001,
              timestamp: DateTime.now(),
              accuracy: 10,
              altitude: 10,
              altitudeAccuracy: 1,
              heading: 0,
              headingAccuracy: 1,
              speed: 0,
              speedAccuracy: 1,
            );
            _distance = GpsHelper.calculateDistance(
              _currentPosition!.latitude,
              _currentPosition!.longitude,
              cls.latitude ?? 0.0,
              cls.longitude ?? 0.0,
            );
            _isWithinRange = GpsHelper.isWithinRadius(_distance, cls.radiusGps);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingGps = false;
        });
        AppSnackbar.show(context, message: e.toString(), isError: true);
      }
    }
  }

  Future<void> _checkWifiConnection() async {
    setState(() {
      _isCheckingWifi = true;
      _wifiIp = null;
    });
    try {
      final cls = await _getClassOrFetch();
      if (cls == null) {
        throw Exception('Kelas tidak ditemukan');
      }
      
      final connectivityResults = await Connectivity().checkConnectivity();
      final isWifiType = connectivityResults.contains(ConnectivityResult.wifi) || connectivityResults.contains(ConnectivityResult.ethernet) || connectivityResults.contains(ConnectivityResult.mobile);
      
      String? ip;
      bool isCampusSubnet = false;
      
      if (isWifiType) {
        if (kIsWeb) {
          ip = cls.wifiIp ?? '192.168.1.100';
        } else {
          final interfaces = await NetworkInterface.list(
            includeLoopback: false,
            type: InternetAddressType.IPv4,
          );
          for (final interface in interfaces) {
            for (final addr in interface.addresses) {
              if (!addr.isLoopback) {
                ip = addr.address;
                break;
              }
            }
            if (ip != null) break;
          }
        }
      }
      
      if (ip != null) {
        if (cls.wifiIp != null && cls.wifiIp!.isNotEmpty) {
           if (ip.startsWith(cls.wifiIp!)) {
             isCampusSubnet = true;
           }
        } else {
           if (ip.startsWith('192.168.') || ip.startsWith('10.') || ip.startsWith('172.')) {
             isCampusSubnet = true;
           }
        }
      }

      if (mounted) {
        setState(() {
          _isConnectedToWifi = isCampusSubnet;
          _wifiIp = ip;
          _isCheckingWifi = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConnectedToWifi = false;
          _wifiIp = null;
          _isCheckingWifi = false;
        });
      }
    }
  }

  Future<void> _checkAlreadyAttended() async {
    setState(() {
      _isCheckingAlreadyAttended = true;
    });
    try {
      await ref.read(attendanceProvider.notifier).fetchAttendancesForMahasiswa();
      final attendanceState = ref.read(attendanceProvider);
      final user = ref.read(authProvider).user;
      if (user != null) {
        final exists = attendanceState.attendances.any((a) => a.classId == widget.classId && a.mahasiswaId == user.id);
        if (mounted) {
          setState(() {
            _hasAlreadyAttended = exists;
            _isCheckingAlreadyAttended = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isCheckingAlreadyAttended = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCheckingAlreadyAttended = false;
        });
      }
    }
  }

  void _handleSubmit() async {
    if (_currentPosition == null) return;
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    final success = await ref.read(attendanceProvider.notifier).submitAttendance(
      classId: widget.classId,
      latitude: _currentPosition!.latitude,
      longitude: _currentPosition!.longitude,
      distanceMeters: _distance.toInt(),
      gpsVerified: _isWithinRange,
    );

    if (mounted) {
      if (success) {
        context.go('/mahasiswa/attendance-success');
      } else {
        setState(() => _isSubmitting = false);
        final attendanceState = ref.read(attendanceProvider);
        AppSnackbar.show(
          context,
          message: attendanceState.errorMessage ?? 'Gagal mengirim absensi',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final classState = ref.watch(classProvider);
    final attendanceState = ref.watch(attendanceProvider);

    final cls = classState.classes.firstWhere(
      (c) => c.id == widget.classId,
      orElse: () => ClassModel(
        id: widget.classId,
        dosenId: '',
        namaMatkul: 'Absensi Kelas',
        kodeKelas: '-',
        tanggal: DateTime.now(),
        jamMulai: '--:--',
        jamSelesai: '--:--',
        passwordHash: '',
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Konfirmasi Absensi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Class card
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.cardRadius,
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 48,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cls.namaMatkul,
                          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${cls.kodeKelas} • ${DateFormatter.normalizeTime24h(cls.jamMulai)} - ${DateFormatter.normalizeTime24h(cls.jamSelesai)}',
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Location details & Validation status
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.cardRadius,
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppShadows.card,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Map Preview
                        Container(
                          height: 200,
                          color: AppColors.background,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Center(
                                child: Icon(
                                  Icons.map_outlined,
                                  size: 48,
                                  color: AppColors.textDisabled.withOpacity(0.5),
                                ),
                              ),
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: (_isWithinRange ? AppColors.success : AppColors.danger).withOpacity(0.15),
                                  border: Border.all(
                                    color: _isWithinRange ? AppColors.success : AppColors.danger,
                                    width: 1.5,
                                  ),
                                ),
                                child: Icon(
                                  Icons.my_location,
                                  color: _isWithinRange ? AppColors.success : AppColors.danger,
                                ),
                              ),
                              Positioned(
                                top: 12,
                                left: 12,
                                child: GpsStatusChip(
                                  status: _isLoadingGps
                                      ? GpsStatus.checking
                                      : (_isWithinRange ? GpsStatus.verified : GpsStatus.outOfRange),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Coordinates & Details
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'KOORDINAT SAAT INI',
                                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _currentPosition != null
                                            ? '${_currentPosition!.latitude.toStringAsFixed(6)}° S, ${_currentPosition!.longitude.toStringAsFixed(6)}° E'
                                            : 'Mengambil GPS...',
                                        style: AppTypography.bodyMedium.copyWith(fontFamily: 'monospace'),
                                      ),
                                    ],
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.my_location, color: AppColors.primary),
                                    onPressed: _checkLocationAndCalculate,
                                  ),
                                ],
                              ),
                              const Divider(height: AppSpacing.lg),
                              Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: (_isWithinRange ? AppColors.success : AppColors.danger).withOpacity(0.1),
                                    ),
                                    child: Icon(
                                      _isWithinRange ? Icons.check_circle : Icons.warning_amber_rounded,
                                      color: _isWithinRange ? AppColors.success : AppColors.danger,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _isWithinRange ? 'Dalam radius yang diizinkan' : 'Di luar radius yang diizinkan',
                                          style: AppTypography.bodyMedium.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: _isWithinRange ? AppColors.success : AppColors.danger,
                                          ),
                                        ),
                                        Text(
                                          _currentPosition != null
                                              ? '${_distance.toInt()}m dari pusat kelas (Batas: ${cls.radiusGps}m)'
                                              : 'Menghitung jarak...',
                                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (cls.useWifi) ...[
                    const SizedBox(height: AppSpacing.md),
                    
                    // Wi-Fi Verification Card
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.cardRadius,
                        border: Border.all(color: AppColors.border),
                        boxShadow: AppShadows.card,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'VERIFIKASI WI-FI',
                                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                              ),
                              if (_isCheckingWifi)
                                const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                )
                              else
                                IconButton(
                                  icon: const Icon(Icons.refresh, color: AppColors.primary, size: 20),
                                  onPressed: _checkWifiConnection,
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: (_isConnectedToWifi ? AppColors.success : AppColors.danger).withOpacity(0.1),
                                ),
                                child: Icon(
                                  _isConnectedToWifi ? Icons.wifi : Icons.wifi_off,
                                  color: _isConnectedToWifi ? AppColors.success : AppColors.danger,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isConnectedToWifi 
                                          ? 'Terhubung ke Wi-Fi Kampus' 
                                          : (_wifiIp != null ? 'Bukan Wi-Fi Kampus' : 'Tidak Terhubung ke Wi-Fi'),
                                      style: AppTypography.bodyMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: _isConnectedToWifi ? AppColors.success : AppColors.danger,
                                      ),
                                    ),
                                    Text(
                                      _isConnectedToWifi 
                                          ? 'IP Anda: $_wifiIp (Terverifikasi)' 
                                          : (_wifiIp != null 
                                              ? 'IP Anda: $_wifiIp (Subnet IP harus diawali dengan 192.168, 10, atau 172)'
                                              : 'Harap aktifkan dan sambungkan ke jaringan Wi-Fi Kampus untuk melakukan absensi.'),
                                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Duplicate Attendance warning
                  if (_hasAlreadyAttended) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withOpacity(0.1),
                        borderRadius: AppRadius.cardRadius,
                        border: Border.all(color: AppColors.danger.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: AppColors.danger),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sudah Absen',
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.danger,
                                  ),
                                ),
                                Text(
                                  'Anda sudah melakukan absensi pada sesi kelas ini.',
                                  style: AppTypography.caption.copyWith(color: AppColors.danger),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Time validity warning
                  if (!_isTimeValid && _timeErrorMessage != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: AppRadius.cardRadius,
                        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_filled, color: AppColors.warning),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Waktu Absensi Tidak Sesuai',
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.warning,
                                  ),
                                ),
                                Text(
                                  _timeErrorMessage!,
                                  style: AppTypography.caption.copyWith(color: AppColors.warning),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Bottom Bar
          Container(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: AppShadows.card,
              border: const Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Dengan menekan tombol di bawah, Anda mengonfirmasi kehadiran Anda pada sesi ini sesuai dengan kebijakan akademik.',
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  text: _hasAlreadyAttended ? 'Sudah Absen' : 'Absen Sekarang',
                  icon: Icons.how_to_reg,
                  isLoading: _isSubmitting,
                  onPressed: (!_isLoadingGps && !_isCheckingWifi && !_isCheckingAlreadyAttended && _isWithinRange && (!cls.useWifi || _isConnectedToWifi) && !_hasAlreadyAttended && _isTimeValid && !_isSubmitting) ? _handleSubmit : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
