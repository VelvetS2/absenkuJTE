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
import '../../shared/widgets/initial_avatar.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/loading_skeleton.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../../core/utils/date_formatter.dart';
import '../../providers/state_providers.dart';
import '../../../data/models/class_model.dart';
import '../../../main.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as fs;

class DosenDashboardScreen extends ConsumerStatefulWidget {
  const DosenDashboardScreen({super.key});

  @override
  ConsumerState<DosenDashboardScreen> createState() => _DosenDashboardScreenState();
}

class _DosenDashboardScreenState extends ConsumerState<DosenDashboardScreen> {
  int _totalStudents = 0;
  bool _loadingStats = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(classProvider.notifier).fetchClasses();
      _loadStats();
    });
  }

  Future<void> _loadStats() async {
    if (isOfflineMode) {
      setState(() {
        _totalStudents = 3;
      });
      return;
    }

    setState(() => _loadingStats = true);
    try {
      final user = ref.read(authProvider).user;
      if (user == null) return;

      final classesSnapshot = await fs.FirebaseFirestore.instance
          .collection('classes')
          .where('dosen_id', isEqualTo: user.id)
          .get();

      final classIds = classesSnapshot.docs.map((doc) => doc.id).toList();
      if (classIds.isEmpty) {
        setState(() {
          _totalStudents = 0;
          _loadingStats = false;
        });
        return;
      }

      final attendanceSnapshot = await fs.FirebaseFirestore.instance
          .collection('attendances')
          .get();

      final uniqueStudents = attendanceSnapshot.docs
          .where((doc) => classIds.contains(doc.data()['class_id']))
          .map((doc) => doc.data()['mahasiswa_id'])
          .toSet();

      setState(() {
        _totalStudents = uniqueStudents.length;
        _loadingStats = false;
      });
    } catch (e) {
      debugPrint('Error loading stats: $e');
      setState(() => _loadingStats = false);
    }
  }

  Future<bool?> _showConfirmDialog(String title, String content) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final classState = ref.watch(classProvider);
    final user = authState.user;

    final todayStr = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());

    // Grouping classes by kodeKelas for "Kelas Anda" display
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
            await _loadStats();
          },
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              // Header
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hei, ${user?.fullName.split(',').first ?? 'Dosen'} 👋',
                              style: AppTypography.h2,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              todayStr,
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      InitialAvatar(
                        name: user?.fullName ?? '',
                        size: AvatarSize.md,
                      ),
                    ],
                  ),
                ),
              ),

              // Stats Row
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    height: 104,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                         _buildStatCard(
                          icon: PhosphorIcons.graduationCap,
                          value: '${groupedClasses.length}',
                          label: 'Total Kelas',
                          bgColor: const Color(0xFFD3E4FF),
                          textColor: const Color(0xFF004882),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        _buildStatCard(
                          icon: PhosphorIcons.broadcast,
                          value: '${classState.classes.where((c) => c.status == 'aktif').length}',
                          label: 'Sesi Aktif',
                          bgColor: const Color(0xFFFFDDB2),
                          textColor: const Color(0xFF60410c),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        _buildStatCard(
                          icon: PhosphorIcons.users,
                          value: _loadingStats ? '...' : '$_totalStudents',
                          label: 'Mahasiswa',
                          bgColor: AppColors.primary,
                          textColor: AppColors.textOnPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // CSV Import Banner
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding, vertical: AppSpacing.sm),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.05),
                      borderRadius: AppRadius.cardRadius,
                      border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                    ),
                    child: Row(
                      children: [
                        Icon(PhosphorIcons.fileCsv, color: AppColors.primary, size: 28),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Import Data Dosen & Mahasiswa',
                                style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Unduh template dan import data dari file CSV.',
                                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => context.push('/dosen/import-data'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textOnPrimary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            minimumSize: Size.zero,
                          ),
                          child: const Text('Mulai'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Title and Action
              SliverPadding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.screenPadding,
                  right: AppSpacing.screenPadding,
                  top: AppSpacing.lg,
                  bottom: AppSpacing.md,
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Kelas Anda',
                        style: AppTypography.h3,
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Tambah Kelas'),
                        onPressed: () => context.push('/dosen/create-class'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(120, 36),
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          side: const BorderSide(color: AppColors.primary),
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Class List
              if (classState.isLoading)
                const SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        SkeletonCard(height: 120),
                        const SizedBox(height: 12),
                        SkeletonCard(height: 120),
                      ],
                    ),
                  ),
                )
              else if (classState.classes.isEmpty)
                const SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                  sliver: SliverToBoxAdapter(
                    child: EmptyState(
                      title: 'Belum Ada Kelas',
                      description: 'Silakan tambah kelas baru untuk memulai absensi digital.',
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
                        return _buildClassCard(item, groupedClasses);
                      },
                      childCount: displayClasses.length,
                    ),
                  ),
                ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0, isDosen: true),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      width: 130,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.cardRadius,
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: textColor, size: 24),
          const Spacer(),
          Text(
            value,
            style: AppTypography.h1.copyWith(color: textColor, height: 1.1),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: textColor.withOpacity(0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassCard(ClassModel item, Map<String, List<ClassModel>> groupedClasses) {
    final sessions = groupedClasses[item.kodeKelas] ?? [];
    final hasActiveSession = sessions.any((s) => s.status == 'aktif');
    final dateFormatted = DateFormat('d MMM yyyy', 'id_ID').format(item.tanggal);
    
    Color indicatorColor = AppColors.textDisabled;
    if (hasActiveSession) {
      indicatorColor = AppColors.secondary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.cardRadius,
        child: InkWell(
          onTap: () => context.push('/dosen/class/${item.id}'),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Status Stripe
                Container(
                  width: 4,
                  color: indicatorColor,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.namaMatkul,
                          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.kodeKelas} • ${sessions.length} Sesi',
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.calendar_month, size: 12, color: AppColors.textSecondary),
                                const SizedBox(width: 4),
                                Text(
                                  'Sesi Terbaru: $dateFormatted',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.schedule, size: 12, color: AppColors.textSecondary),
                                const SizedBox(width: 4),
                                Text(
                                  '${DateFormatter.normalizeTime24h(item.jamMulai)} - ${DateFormatter.normalizeTime24h(item.jamSelesai)}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: Row(
                    children: [
                      StatusBadge(
                        variant: hasActiveSession ? StatusBadgeVariant.aktif : StatusBadgeVariant.selesai,
                        label: hasActiveSession ? 'aktif' : 'selesai',
                      ),
                       PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, size: 20, color: AppColors.textSecondary),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onSelected: (value) async {
                          if (value == 'detail') {
                            context.push('/dosen/class/${item.id}');
                          } else if (value == 'delete_session') {
                            final confirm = await _showConfirmDialog(
                              'Hapus Sesi?',
                              'Apakah Anda yakin ingin menghapus sesi tanggal ${DateFormat('dd MMM yyyy').format(item.tanggal)} ini?',
                            );
                            if (confirm == true && mounted) {
                              await ref.read(classProvider.notifier).deleteClassSession(item.id);
                              _loadStats();
                              AppSnackbar.show(context, message: 'Sesi kelas berhasil dihapus');
                            }
                          } else if (value == 'delete_course') {
                            final confirm = await _showConfirmDialog(
                              'Hapus Seluruh Kelas?',
                              'Apakah Anda yakin ingin menghapus seluruh sesi kelas "${item.namaMatkul}"?',
                            );
                            if (confirm == true && mounted) {
                              await ref.read(classProvider.notifier).deleteCourse(item.kodeKelas);
                              _loadStats();
                              AppSnackbar.show(context, message: 'Seluruh sesi kelas berhasil dihapus');
                            }
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'detail',
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, size: 18, color: AppColors.textPrimary),
                                SizedBox(width: 8),
                                Text('Detail Kelas'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete_session',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                                SizedBox(width: 8),
                                Text('Hapus Sesi Ini'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete_course',
                            child: Row(
                              children: [
                                Icon(Icons.delete_forever_outlined, size: 18, color: AppColors.danger),
                                SizedBox(width: 8),
                                Text('Hapus Seluruh Kelas'),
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
        ),
      ),
    );
  }
}
