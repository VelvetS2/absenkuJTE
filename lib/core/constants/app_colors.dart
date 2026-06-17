import 'package:flutter/material.dart';

/// Color tokens extracted from sistem-absensi/ design files
abstract class AppColors {
  // Primary Palette
  static const Color primary = Color(0xFF1E3A5F);      // Deep Navy Blue
  static const Color secondary = Color(0xFF2E86DE);    // Bright Cobalt Blue
  static const Color accent = Color(0xFF00C896);       // Emerald Green

  // Semantic Colors
  static const Color success = Color(0xFF00C896);
  static const Color warning = Color(0xFFF39C12);
  static const Color danger = Color(0xFFE74C3C);
  static const Color info = Color(0xFF2E86DE);

  // Background & Surface
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF9FAFB);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textDisabled = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Border
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderFocus = Color(0xFF2E86DE);

  // Status Badge Colors
  static const Color hadirBg = Color(0xFFECFDF5);
  static const Color hadirText = Color(0xFF00C896);
  static const Color tidakHadirBg = Color(0xFFFEE2E2);
  static const Color tidakHadirText = Color(0xFFE74C3C);
  static const Color aktifBg = Color(0xFFEFF6FF);
  static const Color aktifText = Color(0xFF2E86DE);
  static const Color selesaiBg = Color(0xFFF3F4F6);
  static const Color selesaiText = Color(0xFF6B7280);

  // GPS Status
  static const Color gpsVerifiedBg = Color(0xFFECFDF5);
  static const Color gpsVerifiedText = Color(0xFF00C896);
  static const Color gpsOutRangeBg = Color(0xFFFEE2E2);
  static const Color gpsOutRangeText = Color(0xFFE74C3C);
  static const Color gpsCheckingBg = Color(0xFFEFF6FF);
  static const Color gpsCheckingText = Color(0xFF2E86DE);

  // Shimmer
  static const Color shimmerBase = Color(0xFFE5E7EB);
  static const Color shimmerHighlight = Color(0xFFF9FAFB);
}
