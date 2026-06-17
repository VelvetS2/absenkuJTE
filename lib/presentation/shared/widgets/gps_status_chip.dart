import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_radius.dart';

enum GpsStatus { checking, verified, outOfRange }

class GpsStatusChip extends StatelessWidget {
  final GpsStatus status;

  const GpsStatusChip({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    IconData icon;
    String label;

    switch (status) {
      case GpsStatus.checking:
        bgColor = AppColors.gpsCheckingBg;
        textColor = AppColors.gpsCheckingText;
        icon = Icons.gps_fixed;
        label = 'Memeriksa GPS';
        break;
      case GpsStatus.verified:
        bgColor = AppColors.gpsVerifiedBg;
        textColor = AppColors.gpsVerifiedText;
        icon = Icons.check_circle;
        label = 'Lokasi Sesuai';
        break;
      case GpsStatus.outOfRange:
        bgColor = AppColors.gpsOutRangeBg;
        textColor = AppColors.gpsOutRangeText;
        icon = Icons.error;
        label = 'Di Luar Jangkauan';
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.pillRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == GpsStatus.checking)
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: textColor,
              ),
            )
          else
            Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.label.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
