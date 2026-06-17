import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_typography.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class AppSnackbar {
  static void show(BuildContext context, {required String message, bool isError = false}) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.hideCurrentSnackBar();
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? PhosphorIcons.warningCircleFill : PhosphorIcons.checkCircleFill,
              color: AppColors.textOnPrimary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textOnPrimary),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.danger : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
        margin: const EdgeInsets.all(20),
        elevation: 6,
      ),
    );
  }
}
