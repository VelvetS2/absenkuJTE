import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../providers/state_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  void _navigateToNext() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    final authState = ref.read(authProvider);
    if (authState.user != null) {
      if (authState.user!.role.toLowerCase() == 'dosen') {
        context.go('/dosen/dashboard');
      } else {
        context.go('/mahasiswa/dashboard');
      }
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary,
              Color(0xFF0F1E3D),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Decorative background lights
            Positioned(
              top: -100,
              left: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondary.withOpacity(0.15),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon/Logo Container
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surface.withOpacity(0.1),
                      border: Border.all(
                        color: AppColors.surface.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          Icons.school,
                          size: 48,
                          color: AppColors.textOnPrimary,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.accent,
                              border: Border.fromBorderSide(BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              )),
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 16,
                              color: AppColors.textOnPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .scale(duration: 800.ms, curve: Curves.easeOutBack)
                      .fadeIn(duration: 600.ms),
                  const SizedBox(height: 24),
                  // Typography
                  Text(
                    'AbsenKu',
                    style: AppTypography.h1.copyWith(
                      color: AppColors.textOnPrimary,
                      letterSpacing: -1,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 600.ms)
                      .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
                  const SizedBox(height: 8),
                  Text(
                    'Sistem Absensi Digital',
                    style: AppTypography.bodyLarge.copyWith(
                      color: AppColors.textOnPrimary.withOpacity(0.8),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 500.ms, duration: 600.ms)
                      .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
                ],
              ),
            ),
            // Bottom Loader Area
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 88.0),
                child: SizedBox(
                  width: 40,
                  height: 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(3, (index) {
                      return Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.textOnPrimary,
                        ),
                      )
                          .animate(
                            onPlay: (controller) => controller.repeat(),
                          )
                          .scale(
                            duration: 600.ms,
                            delay: (index * 150).ms,
                            begin: const Offset(1, 1),
                            end: const Offset(1.5, 1.5),
                          )
                          .then()
                          .scale(
                            duration: 600.ms,
                            begin: const Offset(1.5, 1.5),
                            end: const Offset(1, 1),
                          );
                    }),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
