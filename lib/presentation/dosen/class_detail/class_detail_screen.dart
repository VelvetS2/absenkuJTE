import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/initial_avatar.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/loading_skeleton.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../../core/utils/excel_exporter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../providers/state_providers.dart';
import '../../../data/models/class_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/attendance_model.dart';
import 'edit_class_screen.dart';

class ClassDetailScreen extends ConsumerStatefulWidget {
  final String classId;

  const ClassDetailScreen({super.key, required this.classId});

  @override
  ConsumerState<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends ConsumerState<ClassDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  late String _currentClassId;

  @override
  void initState() {
    super.initState();
    _currentClassId = widget.classId;
    _tabController = TabController(length: 3, vsync: this);
    Future.microtask(() {
      ref.read(attendanceProvider.notifier).fetchAttendancesForClass(_currentClassId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleEndClass() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Akhiri Sesi Kelas?'),
        content: const Text('Mahasiswa tidak akan bisa melakukan absen setelah sesi ini diakhiri.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Akhiri', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(classProvider.notifier).endClass(_currentClassId);
      if (mounted) {
        AppSnackbar.show(
          context,
          message: 'Sesi kelas berhasil diakhiri',
        );
      }
    }
  }

  void _handleDeleteOptions(ClassModel cls) async {
    final deleteChoice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kelas / Sesi?'),
        content: const Text(
          'Pilih jenis penghapusan yang ingin Anda lakukan. Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'cancel'),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'session'),
            child: const Text('Hapus Sesi Ini', style: TextStyle(color: AppColors.danger)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'course'),
            child: const Text('Hapus Seluruh Kelas', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (deleteChoice == 'session') {
      final success = await ref.read(classProvider.notifier).deleteClassSession(_currentClassId);
      if (mounted && success) {
        AppSnackbar.show(context, message: 'Sesi kelas berhasil dihapus');
        context.pop(); // Go back to dashboard
      }
    } else if (deleteChoice == 'course') {
      final success = await ref.read(classProvider.notifier).deleteCourse(cls.kodeKelas);
      if (mounted && success) {
        AppSnackbar.show(context, message: 'Seluruh sesi kelas ${cls.namaMatkul} berhasil dihapus');
        context.pop(); // Go back to dashboard
      }
    }
  }

  void _handleExportExcel(String className, String classCode) async {
    final attendances = ref.read(attendanceProvider).attendances;
    if (attendances.isEmpty) {
      AppSnackbar.show(
        context,
        message: 'Tidak ada daftar hadir untuk diexport',
        isError: true,
      );
      return;
    }

    final classState = ref.read(classProvider);
    final cls = classState.classes.firstWhere(
      (c) => c.id == _currentClassId,
      orElse: () => ClassModel(
        id: _currentClassId,
        dosenId: '',
        namaMatkul: className,
        kodeKelas: classCode,
        tanggal: DateTime.now(),
        jamMulai: '--:--',
        jamSelesai: '--:--',
        passwordHash: '',
      ),
    );

    AppSnackbar.show(
      context,
      message: 'Mengekspor laporan Excel...',
    );

    final profilesMap = ref.read(attendanceProvider).studentProfiles;

    try {
      await ExcelExporter.exportAttendanceToExcel(cls, attendances, profilesMap);
      if (mounted) {
        AppSnackbar.show(
          context,
          message: 'Laporan berhasil diexport!',
        );
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.show(
          context,
          message: 'Gagal mengekspor laporan: $e',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final classState = ref.watch(classProvider);
    final attendanceState = ref.watch(attendanceProvider);

    // Find class data from provider classes list
    final cls = classState.classes.firstWhere(
      (c) => c.id == _currentClassId,
      orElse: () => ClassModel(
        id: _currentClassId,
        dosenId: '',
        namaMatkul: 'Detail Kelas',
        kodeKelas: '-',
        tanggal: DateTime.now(),
        jamMulai: '--:--',
        jamSelesai: '--:--',
        passwordHash: '',
      ),
    );

    // Find all classes of the same course
    final subjectClasses = classState.classes.where((c) => c.namaMatkul == cls.namaMatkul && c.kodeKelas == cls.kodeKelas).toList();
    // Sort by date descending
    subjectClasses.sort((a, b) => b.tanggal.compareTo(a.tanggal));

    final isClassActive = cls.status == 'aktif';

    // Filter students by search query
    final filteredAttendances = attendanceState.attendances.where((a) {
      final profile = attendanceState.studentProfiles[a.mahasiswaId];
      final studentName = profile?.fullName ?? 'Mahasiswa ${a.mahasiswaId}';
      final nim = profile?.nimNidn ?? '-';
      return studentName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          nim.contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kelas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (isClassActive)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Kelas',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditClassScreen(classModel: cls),
                  ),
                );
              },
            ),
          if (isClassActive)
            IconButton(
              icon: const Icon(Icons.stop_circle_outlined, color: AppColors.warning),
              tooltip: 'Akhiri Sesi',
              onPressed: _handleEndClass,
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
            tooltip: 'Hapus Kelas/Sesi',
            onPressed: () => _handleDeleteOptions(cls),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Info Panel
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cls.namaMatkul,
                            style: AppTypography.h2,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${cls.kodeKelas} • Semester Ganjil',
                            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(
                      variant: cls.status == 'aktif' ? StatusBadgeVariant.aktif : StatusBadgeVariant.selesai,
                      label: cls.status,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                // Info Chips
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    if (subjectClasses.length > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        height: 34,
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _currentClassId,
                            icon: const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary, size: 18),
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                            onChanged: (String? newValue) {
                              if (newValue != null && newValue != _currentClassId) {
                                setState(() {
                                  _currentClassId = newValue;
                                });
                                ref.read(attendanceProvider.notifier).fetchAttendancesForClass(newValue);
                              }
                            },
                            items: subjectClasses.map<DropdownMenuItem<String>>((ClassModel c) {
                              final formattedDate = DateFormat('dd MMM yyyy').format(c.tanggal);
                              return DropdownMenuItem<String>(
                                value: c.id,
                                child: Text('Sesi $formattedDate (${DateFormatter.normalizeTime24h(c.jamMulai)})'),
                              );
                            }).toList(),
                          ),
                        ),
                      )
                    else
                      _buildInfoChip(
                        icon: Icons.calendar_today_outlined,
                        label: DateFormat('E, d MMM yyyy', 'id_ID').format(cls.tanggal),
                      ),
                    _buildInfoChip(
                      icon: Icons.schedule_outlined,
                      label: '${DateFormatter.normalizeTime24h(cls.jamMulai)} - ${DateFormatter.normalizeTime24h(cls.jamSelesai)}',
                    ),
                    if (cls.passwordHash.isNotEmpty)
                      _buildInfoChip(
                        icon: Icons.key_outlined,
                        label: cls.passwordHash,
                      ),
                    _buildInfoChip(
                      icon: Icons.people_outline,
                      label: '${attendanceState.attendances.length} Terdaftar',
                    ),
                    _buildInfoChip(
                      icon: Icons.check_circle_outline,
                      label: '${attendanceState.attendances.where((a) => a.status == 'hadir').length} Hadir',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tabs header
          TabBar(
            controller: _tabController,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            labelStyle: AppTypography.label.copyWith(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: 'Daftar Hadir'),
              Tab(text: 'Statistik'),
              Tab(text: 'Anggota Kelas'),
            ],
          ),

          // Tab views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Attendee List (Present Only)
                _buildAttendeeTab(filteredAttendances.where((a) => a.status == 'hadir').toList(), attendanceState.isLoading),

                // Tab 2: Statistics
                _buildStatsTab(attendanceState.attendances),

                // Tab 3: All Class Members
                _buildMembersTab(filteredAttendances, attendanceState.isLoading),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _handleExportExcel(cls.namaMatkul, cls.kodeKelas),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        child: const Icon(Icons.download_rounded),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendeeTab(List<AttendanceModel> list, bool isLoading) {
    final attendanceState = ref.watch(attendanceProvider);
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          children: [
            SkeletonCard(height: 72),
            SizedBox(height: 12),
            SkeletonCard(height: 72),
            SizedBox(height: 12),
            SkeletonCard(height: 72),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Search field
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: AppTextField(
            controller: _searchController,
            hint: 'Cari mahasiswa...',
            prefixIcon: const Icon(Icons.search),
            onChanged: (val) {
              setState(() {
                _searchQuery = val;
              });
            },
          ),
        ),

        // Attendee list
        Expanded(
          child: list.isEmpty
              ? const Center(
                  child: EmptyState(
                    title: 'Tidak Ada Mahasiswa',
                    description: 'Belum ada mahasiswa yang masuk ke sesi ini.',
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                  itemCount: list.length,
                  separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final item = list[index];
                    final profile = attendanceState.studentProfiles[item.mahasiswaId];
                    final studentName = profile?.fullName ?? 'Mahasiswa ${item.mahasiswaId}';
                    final nim = profile?.nimNidn ?? '-';

                    return Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.border),
                        borderRadius: AppRadius.cardRadius,
                      ),
                      child: Row(
                        children: [
                          InitialAvatar(
                            name: studentName,
                            size: AvatarSize.md,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  studentName,
                                  style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  nim,
                                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          StatusBadge(
                            variant: item.status == 'hadir' ? StatusBadgeVariant.hadir : StatusBadgeVariant.tidakHadir,
                            label: item.status == 'hadir' ? 'Hadir' : 'Alpa',
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStatsTab(List<AttendanceModel> list) {
    final present = list.where((a) => a.status == 'hadir').length;
    final absent = list.where((a) => a.status == 'tidak_hadir').length;
    final total = list.length == 0 ? 1 : list.length;
    final rate = (present / total) * 100;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ikhtisar Sesi',
            style: AppTypography.label.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.cardRadius,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatMetric('Hadir', '$present', AppColors.success),
                _buildStatMetric('Absen', '$absent', AppColors.danger),
                _buildStatMetric('Tingkat Kehadiran', '${rate.toStringAsFixed(0)}%', AppColors.primary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatMetric(String title, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.h1.copyWith(color: color),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          title,
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildMembersTab(List<AttendanceModel> list, bool isLoading) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          children: [
            SkeletonCard(height: 72),
            SizedBox(height: 12),
            SkeletonCard(height: 72),
          ],
        ),
      );
    }

    final attendanceState = ref.watch(attendanceProvider);

    return Column(
      children: [
        // Search field
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: AppTextField(
            controller: _searchController,
            hint: 'Cari anggota kelas...',
            prefixIcon: const Icon(Icons.search),
            onChanged: (val) {
              setState(() {
                _searchQuery = val;
              });
            },
          ),
        ),

        // Members list
        Expanded(
          child: list.isEmpty
              ? const Center(
                  child: EmptyState(
                    title: 'Tidak Ada Anggota',
                    description: 'Belum ada mahasiswa yang terdaftar di kelas ini.',
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
                  itemCount: list.length,
                  separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final item = list[index];
                    final profile = attendanceState.studentProfiles[item.mahasiswaId];
                    final studentName = profile?.fullName ?? 'Mahasiswa ${item.mahasiswaId}';
                    final nim = profile?.nimNidn ?? '-';
                    final prodi = profile?.prodi ?? 'Teknik Informatika';
                    final email = profile?.email ?? '-';

                    final rate = attendanceState.attendanceRates[item.mahasiswaId] ?? 0.0;
                    final rateStr = '${rate.toStringAsFixed(0)}% Hadir';

                    return Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.border),
                        borderRadius: AppRadius.cardRadius,
                      ),
                      child: Row(
                        children: [
                          InitialAvatar(
                            name: studentName,
                            size: AvatarSize.md,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  studentName,
                                  style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'NPM. $nim • $prodi',
                                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  email,
                                  style: AppTypography.caption.copyWith(color: AppColors.textDisabled, fontSize: 11),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: rate >= 75 ? AppColors.hadirBg : AppColors.tidakHadirBg,
                              borderRadius: AppRadius.pillRadius,
                            ),
                            child: Text(
                              rateStr,
                              style: AppTypography.label.copyWith(
                                color: rate >= 75 ? AppColors.hadirText : AppColors.tidakHadirText,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
