import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_radius.dart';

enum ButtonVariant { primary, secondary, outlined, danger, text }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool isLoading;
  final bool isDisabled;
  final IconData? icon;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveDisabled = isDisabled || isLoading || onPressed == null;

    return SizedBox(
      height: 52,
      width: double.infinity,
      child: switch (variant) {
        ButtonVariant.primary => ElevatedButton(
            onPressed: effectiveDisabled ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
              disabledBackgroundColor: AppColors.primary.withOpacity(0.3),
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
            ),
            child: _buildContent(),
          ),
        ButtonVariant.secondary => ElevatedButton(
            onPressed: effectiveDisabled ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.textOnPrimary,
              disabledBackgroundColor: AppColors.secondary.withOpacity(0.3),
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
            ),
            child: _buildContent(),
          ),
        ButtonVariant.danger => ElevatedButton(
            onPressed: effectiveDisabled ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.textOnPrimary,
              disabledBackgroundColor: AppColors.danger.withOpacity(0.3),
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
            ),
            child: _buildContent(),
          ),
        ButtonVariant.outlined => OutlinedButton(
            onPressed: effectiveDisabled ? null : onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: effectiveDisabled ? AppColors.border : AppColors.primary),
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
            ),
            child: _buildContent(),
          ),
        ButtonVariant.text => TextButton(
            onPressed: effectiveDisabled ? null : onPressed,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
            ),
            child: _buildContent(isTextVariant: true),
          ),
      },
    );
  }

  Widget _buildContent({bool isTextVariant = false}) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: variant == ButtonVariant.outlined || variant == ButtonVariant.text 
              ? AppColors.primary 
              : AppColors.surface,
        ),
      );
    }
    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(
            text,
            style: AppTypography.buttonText,
          ),
        ],
      );
    }
    return Text(
      text,
      style: AppTypography.buttonText,
    );
  }
}
