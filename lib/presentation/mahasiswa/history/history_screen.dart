import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_shadows.dart';
import '../../shared/widgets/bottom_nav_bar.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/loading_skeleton.dart';
import '../../shared/widgets/empty_state.dart';
import '../../providers/state_providers.dart';
import '../../../data/models/class_model.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _selectedMonth = 'Oktober';
  final List<String> _months = ['Oktober', 'September', 'Agustus', 'Juli', 'Juni'];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(classProvider.notifier).fetchClasses();
      ref.read(attendanceProvider.notifier).fetchAttendancesForMahasiswa();
    });
  }

  @override
  Widget build(BuildContext context) {
    final attendanceState = ref.watch(attendanceProvider);
    final classState = ref.watch(classProvider);

    final presentCount = attendanceState.attendances.where((a) => a.status == 'hadir').length;
    final absentCount = attendanceState.attendances.where((a) => a.status == 'tidak_hadir').length;
    final total = attendanceState.attendances.isEmpty ? 1 : attendanceState.attendances.length;
    final rate = (presentCount / total) * 100;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Absensi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/mahasiswa/dashboard'),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Month filters
            Container(
              height: 48,
              margin: const EdgeInsets.only(top: AppSpacing.md),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                scrollDirection: Axis.horizontal,
                itemCount: _months.length,
                separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final month = _months[index];
                  final isSelected = _selectedMonth == month;
                  return ChoiceChip(
                    label: Text(month),
                    selected: isSelected,
                    selectedColor: AppColors.secondary,
                    disabledColor: Colors.transparent,
                    labelStyle: AppTypography.label.copyWith(
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedMonth = month;
                        });
                      }
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Mini Stats Overview
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
              child: Row(
                children: [
                  Expanded(child: _buildSummaryItem('Hadir', '$presentCount', AppColors.primary)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: _buildSummaryItem('Tidak Hadir', '$absentCount', AppColors.danger)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: _buildSummaryItem('Kehadiran', '${rate.toStringAsFixed(0)}%', AppColors.secondary)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Attendance list
            Expanded(
              child: attendanceState.isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.screenPadding),
                      child: Column(
                        children: [
                          SkeletonCard(height: 76),
                          SizedBox(height: 12),
                          SkeletonCard(height: 76),
                          SizedBox(height: 12),
                          SkeletonCard(height: 76),
                        ],
                      ),
                    )
                  : attendanceState.attendances.isEmpty
                      ? const Center(
                          child: EmptyState(
                            title: 'Tidak Ada Riwayat',
                            description: 'Belum ada data absensi untuk bulan ini.',
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                          itemCount: attendanceState.attendances.length,
                          separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final item = attendanceState.attendances[index];
                            final matchedClass = classState.classes.firstWhere(
                              (c) => c.id == item.classId,
                              orElse: () => ClassModel(
                                id: item.classId,
                                dosenId: '',
                                namaMatkul: 'Sesi Perkuliahan',
                                kodeKelas: 'KELAS',
                                tanggal: DateTime.now(),
                                jamMulai: '',
                                jamSelesai: '',
                                passwordHash: '',
                              ),
                            );
                            final className = matchedClass.namaMatkul;
                            final classCode = matchedClass.kodeKelas;

                            final dateFormatted = item.timestampHadir != null
                                ? DateFormat('d MMM yyyy • HH:mm').format(item.timestampHadir!)
                                : '-';

                            final isPresent = item.status == 'hadir';

                            return Container(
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
                                    height: 40,
                                    color: isPresent ? AppColors.success : AppColors.danger,
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          className,
                                          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '$classCode • $dateFormatted',
                                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(
                                    variant: item.status == 'hadir' ? StatusBadgeVariant.hadir : StatusBadgeVariant.tidakHadir,
                                    label: item.status,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1, isDosen: false),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.h2.copyWith(color: color),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
