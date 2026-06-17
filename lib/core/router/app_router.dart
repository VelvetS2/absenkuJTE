import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/splash/splash_screen.dart';
import '../../presentation/auth/login_screen.dart';
import '../../presentation/auth/register_screen.dart';
import '../../presentation/dosen/dashboard/dosen_dashboard_screen.dart';
import '../../presentation/dosen/create_class/create_class_screen.dart';
import '../../presentation/dosen/class_detail/class_detail_screen.dart';
import '../../presentation/dosen/import_data/import_data_screen.dart';
import '../../presentation/mahasiswa/dashboard/mahasiswa_dashboard_screen.dart';
import '../../presentation/mahasiswa/join_class/join_class_screen.dart';
import '../../presentation/mahasiswa/course_detail/course_detail_screen.dart';
import '../../presentation/mahasiswa/attendance/attendance_screen.dart';
import '../../presentation/mahasiswa/attendance/attendance_success_screen.dart';
import '../../presentation/mahasiswa/history/history_screen.dart';
import '../../presentation/mahasiswa/profile/profile_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      redirect: (context, state) => '/login',
    ),
    // Dosen Routes
    GoRoute(
      path: '/dosen/dashboard',
      builder: (context, state) => const DosenDashboardScreen(),
    ),
    GoRoute(
      path: '/dosen/create-class',
      builder: (context, state) => const CreateClassScreen(),
    ),
    GoRoute(
      path: '/dosen/class/:classId',
      builder: (context, state) {
        final classId = state.pathParameters['classId']!;
        return ClassDetailScreen(classId: classId);
      },
    ),
    GoRoute(
      path: '/dosen/import-data',
      builder: (context, state) => const ImportDataScreen(),
    ),
    // Mahasiswa Routes
    GoRoute(
      path: '/mahasiswa/dashboard',
      builder: (context, state) => const MahasiswaDashboardScreen(),
    ),
    GoRoute(
      path: '/mahasiswa/join-class',
      builder: (context, state) => const JoinClassScreen(),
    ),
    GoRoute(
      path: '/mahasiswa/course/:kodeKelas',
      builder: (context, state) {
        final kodeKelas = state.pathParameters['kodeKelas']!;
        return CourseDetailScreen(kodeKelas: kodeKelas);
      },
    ),
    GoRoute(
      path: '/mahasiswa/attendance/:classId',
      builder: (context, state) {
        final classId = state.pathParameters['classId']!;
        return AttendanceScreen(classId: classId);
      },
    ),
    GoRoute(
      path: '/mahasiswa/attendance-success',
      builder: (context, state) => const AttendanceSuccessScreen(),
    ),
    GoRoute(
      path: '/mahasiswa/history',
      builder: (context, state) => const HistoryScreen(),
    ),
    // Shared
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);
