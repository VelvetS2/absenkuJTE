import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_shadows.dart';
import '../../shared/widgets/status_badge.dart';
import '../../providers/state_providers.dart';
import '../../../data/models/class_model.dart';

class AttendanceSuccessScreen extends ConsumerWidget {
  const AttendanceSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceState = ref.watch(attendanceProvider);
    final classState = ref.watch(classProvider);

    // Get the latest attendance submitted
    final latestAttendance = attendanceState.attendances.isNotEmpty
        ? attendanceState.attendances.first
        : null;

    final cls = latestAttendance != null
        ? classState.classes.firstWhere(
            (c) => c.id == latestAttendance.classId,
            orElse: () => ClassModel(
              id: '',
              dosenId: '',
              namaMatkul: 'Kelas Sesi',
              kodeKelas: '-',
              tanggal: DateTime.now(),
              jamMulai: '--:--',
              jamSelesai: '--:--',
              passwordHash: '',
            ),
          )
        : null;

    final timeStr = latestAttendance?.timestampHadir != null
        ? DateFormat('HH:mm:ss').format(latestAttendance!.timestampHadir!)
        : DateFormat('HH:mm:ss').format(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              
              // Success Icon with Scale Animation
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFECFDF5),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 56,
                    color: AppColors.success,
                  ),
                ),
              ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
              const SizedBox(height: AppSpacing.lg),

              // Title
              Text(
                'Absensi Berhasil! 🎉',
                textAlign: TextAlign.center,
                style: AppTypography.h2.copyWith(color: AppColors.primary),
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Kehadiran Anda telah tercatat dalam sistem.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
              ).animate().fadeIn(delay: 350.ms),
              const SizedBox(height: AppSpacing.xl),

              // Summary Card
              if (cls != null)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.cardRadius,
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppShadows.card,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.school, color: AppColors.primary),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cls.namaMatkul,
                                  style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${cls.kodeKelas} • Ruangan',
                                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Divider(),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Waktu Absen', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                          Text(timeStr, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Status Kehadiran', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                          const StatusBadge(
                            variant: StatusBadgeVariant.hadir,
                            label: 'hadir',
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Lokasi GPS', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                          Row(
                            children: [
                              const Icon(Icons.my_location, size: 14, color: AppColors.success),
                              const SizedBox(width: 4),
                              Text(
                                'Terverifikasi ✓',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1, end: 0),
              
              const Spacer(),

              // Action button to go back to Home
              OutlinedButton(
                onPressed: () => context.go('/mahasiswa/dashboard'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  side: const BorderSide(color: AppColors.primary),
                  foregroundColor: AppColors.primary,
                ),
                child: const Text('Kembali ke Beranda'),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
