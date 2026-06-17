import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_shadows.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final bool isDosen;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.isDosen,
  });

  void _onItemTapped(int index, BuildContext context) {
    if (index == currentIndex) return;

    if (isDosen) {
      switch (index) {
        case 0:
          context.go('/dosen/dashboard');
          break;
        case 1:
          context.go('/profile');
          break;
      }
    } else {
      switch (index) {
        case 0:
          context.go('/mahasiswa/dashboard');
          break;
        case 1:
          context.go('/mahasiswa/history');
          break;
        case 2:
          context.go('/profile');
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = isDosen
        ? [
            BottomNavigationBarItem(
              icon: const Icon(PhosphorIcons.house),
              activeIcon: const Icon(PhosphorIcons.houseFill),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: const Icon(PhosphorIcons.user),
              activeIcon: const Icon(PhosphorIcons.userFill),
              label: 'Profil',
            ),
          ]
        : [
            BottomNavigationBarItem(
              icon: const Icon(PhosphorIcons.house),
              activeIcon: const Icon(PhosphorIcons.houseFill),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: const Icon(PhosphorIcons.clockCounterClockwise),
              activeIcon: const Icon(PhosphorIcons.clockCounterClockwiseFill),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(
              icon: const Icon(PhosphorIcons.user),
              activeIcon: const Icon(PhosphorIcons.userFill),
              label: 'Profil',
            ),
          ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: AppShadows.bottomNav,
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => _onItemTapped(index, context),
        items: items,
      ),
    );
  }
}
