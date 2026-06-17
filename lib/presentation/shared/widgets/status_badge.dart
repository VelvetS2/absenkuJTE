import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_radius.dart';

enum StatusBadgeVariant { hadir, tidakHadir, aktif, selesai }

class StatusBadge extends StatelessWidget {
  final StatusBadgeVariant variant;
  final String label;

  const StatusBadge({
    super.key,
    required this.variant,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    switch (variant) {
      case StatusBadgeVariant.hadir:
        bgColor = AppColors.hadirBg;
        textColor = AppColors.hadirText;
        break;
      case StatusBadgeVariant.tidakHadir:
        bgColor = AppColors.tidakHadirBg;
        textColor = AppColors.tidakHadirText;
        break;
      case StatusBadgeVariant.aktif:
        bgColor = AppColors.aktifBg;
        textColor = AppColors.aktifText;
        break;
      case StatusBadgeVariant.selesai:
        bgColor = AppColors.selesaiBg;
        textColor = AppColors.selesaiText;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.pillRadius,
      ),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.label.copyWith(color: textColor, fontSize: 11),
      ),
    );
  }
}
