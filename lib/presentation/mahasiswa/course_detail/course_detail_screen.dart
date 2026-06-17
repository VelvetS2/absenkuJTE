import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_shadows.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../../core/utils/date_formatter.dart';
import '../../providers/state_providers.dart';

class CourseDetailScreen extends ConsumerStatefulWidget {
  final String kodeKelas;
  
  const CourseDetailScreen({super.key, required this.kodeKelas});

  @override
  ConsumerState<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends ConsumerState<CourseDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _refreshData();
    });
  }

  Future<void> _refreshData() async {
    ref.read(classProvider.notifier).fetchClasses();
    ref.read(attendanceProvider.notifier).fetchAttendancesForMahasiswa();
    ref.read(attendanceProvider.notifier).fetchStudentsForCourse(widget.kodeKelas);
  }

  void _handleLeaveClass() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Kelas?'),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari kelas ini? Seluruh riwayat pendaftaran Anda akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await ref.read(classProvider.notifier).leaveClass(widget.kodeKelas);
      if (mounted && success) {
        AppSnackbar.show(
          context,
          message: 'Berhasil keluar dari kelas',
        );
        context.replace('/mahasiswa/dashboard');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final classState = ref.watch(classProvider);
    final attendanceState = ref.watch(attendanceProvider);

    // Get all sessions for this course
    final sessions = classState.classes.where((c) => c.kodeKelas == widget.kodeKelas).toList();
    sessions.sort((a, b) => a.tanggal.compareTo(b.tanggal));

    final courseName = sessions.isNotEmpty ? sessions.first.namaMatkul : widget.kodeKelas;

    // Statistics calculations
    final totalSessions = sessions.length;
    final attendedSessions = sessions.where((s) {
      return attendanceState.attendances.any((a) => a.classId == s.id && a.status == 'hadir');
    }).length;
    final attendancePercentage = totalSessions > 0 ? (attendedSessions / totalSessions) * 100 : 0.0;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: Text(
            'Detail Kelas',
            style: AppTypography.h3.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
              onSelected: (value) {
                if (value == 'leave') {
                  _handleLeaveClass();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'leave',
                  child: Row(
                    children: [
                      Icon(Icons.exit_to_app, color: AppColors.danger, size: 20),
                      SizedBox(width: 8),
                      Text('Keluar Kelas', style: TextStyle(color: AppColors.danger)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _refreshData,
          color: AppColors.primary,
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: _buildCourseHeaderCard(
                    courseName,
                    widget.kodeKelas,
                    totalSessions,
                    attendedSessions,
                    attendancePercentage,
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    const TabBar(
                      labelColor: AppColors.primary,
                      unselectedLabelColor: AppColors.textSecondary,
                      indicatorColor: AppColors.primary,
                      indicatorSize: TabBarIndicatorSize.label,
                      indicatorWeight: 3,
                      tabs: [
                        Tab(text: 'Sesi Absen'),
                        Tab(text: 'Mahasiswa'),
                      ],
                    ),
                  ),
                ),
              ];
            },
            body: TabBarView(
              children: [
                _buildSesiTab(sessions, attendanceState),
                _buildMahasiswaTab(attendanceState),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCourseHeaderCard(
    String courseName,
    String kodeKelas,
    int totalSessions,
    int attendedSessions,
    double attendancePercentage,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.sm,
      ),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  kodeKelas,
                  style: AppTypography.caption.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(
                Icons.school_outlined,
                color: Colors.white,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            courseName,
            style: AppTypography.h2.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            color: Colors.white.withOpacity(0.15),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('Sesi Kelas', totalSessions.toString()),
              _buildStatItem('Kehadiran', '$attendedSessions / $totalSessions'),
              _buildStatItem('Rasio', '${attendancePercentage.toStringAsFixed(0)}%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildSesiTab(List<dynamic> sessions, AttendanceState attendanceState) {
    if (sessions.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada sesi perkuliahan',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: sessions.length,
      itemBuilder: (context, index) {
        final item = sessions[index];
        final hasAttended = attendanceState.attendances.any((a) => a.classId == item.id && a.status == 'hadir');
        
        // Time validity check
        final now = DateTime.now();
        final startParts = DateFormatter.normalizeTime24h(item.jamMulai).split(':');
        final endParts = DateFormatter.normalizeTime24h(item.jamSelesai).split(':');
        bool isFuture = false;
        bool isActive = false;
        
        if (item.status == 'aktif' && startParts.length == 2 && endParts.length == 2) {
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
          } else if (now.isAfter(endDateTime)) {
            isActive = false;
          } else {
            isActive = true;
          }
        } else if (item.status == 'selesai') {
          isActive = false;
          isFuture = false;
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
              border: Border.all(color: AppColors.aktifText.withOpacity(0.3)),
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
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.015),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            onTap: () {
              if (isActive && !hasAttended) {
                context.push('/mahasiswa/attendance/${item.id}');
              } else if (hasAttended) {
                AppSnackbar.show(context, message: 'Anda sudah mengisi absen pada sesi ini');
              } else if (isFuture) {
                AppSnackbar.show(context, message: 'Sesi absen belum dimulai');
              } else {
                AppSnackbar.show(context, message: 'Sesi absen telah berakhir');
              }
            },
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (hasAttended 
                  ? AppColors.success 
                  : (isActive ? AppColors.primary : AppColors.textDisabled)).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasAttended 
                  ? Icons.check_circle_outline_rounded 
                  : (isActive ? Icons.play_circle_outline_rounded : Icons.lock_outline_rounded),
                color: hasAttended 
                  ? AppColors.success 
                  : (isActive ? AppColors.primary : AppColors.textDisabled),
                size: 24,
              ),
            ),
            title: Text(
              'Pertemuan ${index + 1}',
              style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                '$dateFormatted • ${DateFormatter.normalizeTime24h(item.jamMulai)} - ${DateFormatter.normalizeTime24h(item.jamSelesai)}',
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            ),
            trailing: badgeWidget,
          ),
        );
      },
    );
  }

  Widget _buildMahasiswaTab(AttendanceState attendanceState) {
    if (attendanceState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    final profiles = attendanceState.studentProfiles.values.toList();
    if (profiles.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada mahasiswa bergabung',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: profiles.length,
      itemBuilder: (context, index) {
        final profile = profiles[index];
        return Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.015),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primary.withOpacity(0.08),
              child: Text(
                profile.fullName.isNotEmpty ? profile.fullName[0].toUpperCase() : 'M',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            title: Text(
              profile.fullName,
              style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            subtitle: Text(
              profile.nimNidn ?? '-',
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          ),
        );
      },
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.background,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
