import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_shadows.dart';
import '../../shared/widgets/bottom_nav_bar.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/loading_skeleton.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../../core/utils/date_formatter.dart';
import '../../providers/state_providers.dart';
import '../../../data/models/class_model.dart';

class MahasiswaDashboardScreen extends ConsumerStatefulWidget {
  const MahasiswaDashboardScreen({super.key});

  @override
  ConsumerState<MahasiswaDashboardScreen> createState() => _MahasiswaDashboardScreenState();
}

class _MahasiswaDashboardScreenState extends ConsumerState<MahasiswaDashboardScreen> {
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
    final authState = ref.watch(authProvider);
    final attendanceState = ref.watch(attendanceProvider);
    final classState = ref.watch(classProvider);
    final user = authState.user;

    final todayStr = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());

    // Filter today's attendances to see if there's any completed
    final attendedToday = attendanceState.attendances.any((a) {
      if (a.timestampHadir == null) return false;
      final diff = DateTime.now().difference(a.timestampHadir!);
      return diff.inHours < 24;
    });

    final totalClasses = classState.classes.length;
    final attendedClasses = classState.classes.where((cls) {
      return attendanceState.attendances.any((a) => a.classId == cls.id && a.status == 'hadir');
    }).length;
    final attendanceRate = totalClasses > 0 ? (attendedClasses / totalClasses * 100).toInt() : 0;

    // Grouping by kodeKelas for "Kelas Saya" display
    final Map<String, List<ClassModel>> groupedClasses = {};
    for (var cls in classState.classes) {
      if (!groupedClasses.containsKey(cls.kodeKelas)) {
        groupedClasses[cls.kodeKelas] = [];
      }
      groupedClasses[cls.kodeKelas]!.add(cls);
    }
    
    final List<ClassModel> displayClasses = [];
    final nowTime = DateTime.now();

    for (var sessions in groupedClasses.values) {
      sessions.sort((a, b) => b.tanggal.compareTo(a.tanggal));
      ClassModel? todaySession;
      for (var s in sessions) {
        if (s.tanggal.year == nowTime.year && s.tanggal.month == nowTime.month && s.tanggal.day == nowTime.day) {
          todaySession = s;
          break;
        }
      }
      displayClasses.add(todaySession ?? sessions.first);
    }
    displayClasses.sort((a, b) => b.tanggal.compareTo(a.tanggal));

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(classProvider.notifier).fetchClasses();
            await ref.read(attendanceProvider.notifier).fetchAttendancesForMahasiswa();
          },
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              // Header Section
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Hei, ${user?.fullName.split(' ').first ?? 'Mahasiswa'}! 👋',
                        style: AppTypography.h2.copyWith(color: AppColors.primary),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        todayStr,
                        style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),

              // Summary Banner Card
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: attendedToday ? const Color(0xFFECFDF5) : const Color(0xFFFFDDB2),
                      borderRadius: AppRadius.cardRadius,
                      border: Border.all(
                        color: attendedToday ? const Color(0xFF00C896).withOpacity(0.2) : const Color(0xFFEDBF7F).withOpacity(0.3),
                      ),
                      boxShadow: AppShadows.card,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (attendedToday ? AppColors.success : AppColors.warning).withOpacity(0.1),
                          ),
                          child: Icon(
                            attendedToday ? PhosphorIcons.checkCircle : PhosphorIcons.clock,
                            color: attendedToday ? AppColors.success : AppColors.warning,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                attendedToday ? 'Kehadiran Tercatat' : 'Belum Absen Hari Ini',
                                style: AppTypography.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: attendedToday ? const Color(0xFF065F46) : const Color(0xFF503300),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                attendedToday 
                                    ? 'Kehadiran Anda hari ini telah berhasil disimpan' 
                                    : 'Silakan masuk ke sesi kelas untuk presensi',
                                style: AppTypography.caption.copyWith(
                                  color: attendedToday ? const Color(0xFF047857) : const Color(0xFF60410c),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Action Button
              SliverPadding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.screenPadding,
                  right: AppSpacing.screenPadding,
                  top: AppSpacing.lg,
                ),
                sliver: SliverToBoxAdapter(
                  child: AppButton(
                    text: 'Masuk Kelas Baru',
                    icon: Icons.add_circle_outline,
                    onPressed: () => context.push('/mahasiswa/join-class'),
                  ),
                ),
              ),

              // Statistics Section
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding, vertical: AppSpacing.lg),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.cardRadius,
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppShadows.card,
                          ),
                          child: Column(
                            children: [
                              Text(
                                '$totalClasses',
                                style: AppTypography.h3.copyWith(color: AppColors.primary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Sesi Terdaftar',
                                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.cardRadius,
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppShadows.card,
                          ),
                          child: Column(
                            children: [
                              Text(
                                '$attendedClasses',
                                style: AppTypography.h3.copyWith(color: AppColors.success),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Hadir',
                                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.cardRadius,
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppShadows.card,
                          ),
                          child: Column(
                            children: [
                              Text(
                                '$attendanceRate%',
                                style: AppTypography.h3.copyWith(
                                  color: attendanceRate >= 75 ? AppColors.success : AppColors.danger,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Persentase',
                                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Kelas Saya Header
              SliverPadding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.screenPadding,
                  right: AppSpacing.screenPadding,
                  top: AppSpacing.sm,
                  bottom: AppSpacing.md,
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Kelas Terdaftar Anda',
                        style: AppTypography.h3,
                      ),
                      Text(
                        'Pilih kelas untuk absen',
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),

              // Enrolled Classes list
              if (classState.isLoading)
                const SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                  sliver: SliverToBoxAdapter(
                    child: SkeletonCard(height: 80),
                  ),
                )
              else if (classState.classes.isEmpty)
                const SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                  sliver: SliverToBoxAdapter(
                    child: EmptyState(
                      title: 'Belum Ada Kelas',
                      description: 'Silakan klik tombol "Masuk Kelas Baru" untuk bergabung dengan kelas.',
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = displayClasses[index];
                        final hasAttended = attendanceState.attendances.any((a) => a.classId == item.id && a.status == 'hadir');
                        
                        // Time validity check
                        final now = DateTime.now();
                        final startParts = DateFormatter.normalizeTime24h(item.jamMulai).split(':');
                        final endParts = DateFormatter.normalizeTime24h(item.jamSelesai).split(':');
                        bool isFuture = false;
                        bool isActive = false;
                        if (startParts.length == 2 && endParts.length == 2) {
                          final startHour = int.tryParse(startParts[0]) ?? 0;
                          final startMinute = int.tryParse(startParts[1]) ?? 0;
                          final endHour = int.tryParse(endParts[0]) ?? 0;
                          final endMinute = int.tryParse(endParts[1]) ?? 0;

                          final startDateTime = DateTime(
                            item.tanggal.year,
                            item.tanggal.month,
                            item.tanggal.day,
                            startHour,
                            startMinute,
                          );
                          
                          final endDateTime = DateTime(
                            item.tanggal.year,
                            item.tanggal.month,
                            item.tanggal.day,
                            endHour,
                            endMinute,
                          );

                          if (now.isBefore(startDateTime)) {
                            isFuture = true;
                          } else if (!now.isAfter(endDateTime)) {
                            isActive = true;
                          }
                        }

                        Widget badgeWidget;
                        if (hasAttended) {
                          badgeWidget = Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.hadirBg,
                              borderRadius: AppRadius.pillRadius,
                            ),
                            child: Text(
                              'Hadir',
                              style: AppTypography.label.copyWith(color: AppColors.hadirText, fontSize: 11),
                            ),
                          );
                        } else if (isActive) {
                          badgeWidget = Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.aktifBg,
                              borderRadius: AppRadius.pillRadius,
                              border: Border.all(color: AppColors.aktifText.withOpacity(0.5)),
                            ),
                            child: Text(
                              'Buka Absen',
                              style: AppTypography.label.copyWith(color: AppColors.aktifText, fontSize: 11),
                            ),
                          );
                        } else if (isFuture) {
                          badgeWidget = Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.selesaiBg,
                              borderRadius: AppRadius.pillRadius,
                            ),
                            child: Text(
                              'Belum Mulai',
                              style: AppTypography.label.copyWith(color: AppColors.selesaiText, fontSize: 11),
                            ),
                          );
                        } else {
                          badgeWidget = Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.tidakHadirBg,
                              borderRadius: AppRadius.pillRadius,
                            ),
                            child: Text(
                              'Terlewat',
                              style: AppTypography.label.copyWith(color: AppColors.tidakHadirText, fontSize: 11),
                            ),
                          );
                        }

                        final dateFormatted = DateFormat('d MMM yyyy').format(item.tanggal);

                        return Container(
                          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.cardRadius,
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppShadows.card,
                          ),
                          child: InkWell(
                            onTap: () {
                              context.push('/mahasiswa/course/${item.kodeKelas}');
                            },
                            borderRadius: AppRadius.cardRadius,
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: (hasAttended ? AppColors.success : (isActive ? AppColors.primary : AppColors.textDisabled)).withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      hasAttended ? Icons.check_circle : (isActive ? Icons.alarm_on : Icons.lock_clock),
                                      color: hasAttended ? AppColors.success : (isActive ? AppColors.primary : AppColors.textDisabled),
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.namaMatkul,
                                          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${item.kodeKelas} • $dateFormatted • ${DateFormatter.normalizeTime24h(item.jamMulai)} - ${DateFormatter.normalizeTime24h(item.jamSelesai)}',
                                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  badgeWidget,
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: displayClasses.length,
                    ),
                  ),
                ),

              // Riwayat Kehadiran Header
              SliverPadding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.screenPadding,
                  right: AppSpacing.screenPadding,
                  top: AppSpacing.xl,
                  bottom: AppSpacing.md,
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Riwayat Kehadiran',
                        style: AppTypography.h3,
                      ),
                      GestureDetector(
                        onTap: () => context.go('/mahasiswa/history'),
                        child: Text(
                          'Lihat Semua',
                          style: AppTypography.label.copyWith(color: AppColors.secondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Attendance list
              if (attendanceState.isLoading)
                const SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        SkeletonCard(height: 80),
                        SizedBox(height: 12),
                        SkeletonCard(height: 80),
                      ],
                    ),
                  ),
                )
              else if (attendanceState.attendances.isEmpty)
                const SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                  sliver: SliverToBoxAdapter(
                    child: EmptyState(
                      title: 'Belum Ada Kehadiran',
                      description: 'Ikuti kelas dan lakukan absen untuk melihat riwayat di sini.',
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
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
                          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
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
                                decoration: BoxDecoration(
                                  color: isPresent ? AppColors.success : AppColors.danger,
                                  borderRadius: BorderRadius.circular(2),
                                ),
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
                      childCount: attendanceState.attendances.length,
                    ),
                  ),
                ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0, isDosen: false),
    );
  }
}
