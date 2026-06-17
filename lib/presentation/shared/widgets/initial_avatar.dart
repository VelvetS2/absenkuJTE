import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';

enum AvatarSize { sm, md, lg }

class InitialAvatar extends StatelessWidget {
  final String name;
  final AvatarSize size;

  const InitialAvatar({
    super.key,
    required this.name,
    this.size = AvatarSize.md,
  });

  String _getInitials(String name) {
    if (name.isEmpty) return 'A';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    double dimension;
    TextStyle textStyle;

    switch (size) {
      case AvatarSize.sm:
        dimension = 32;
        textStyle = AppTypography.label.copyWith(color: Colors.white, fontSize: 12);
        break;
      case AvatarSize.md:
        dimension = 48;
        textStyle = AppTypography.h3.copyWith(color: Colors.white);
        break;
      case AvatarSize.lg:
        dimension = 64;
        textStyle = AppTypography.h1.copyWith(color: Colors.white, fontSize: 24);
        break;
    }

    return Container(
      width: dimension,
      height: dimension,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        _getInitials(name),
        style: textStyle,
      ),
    );
  }
}
