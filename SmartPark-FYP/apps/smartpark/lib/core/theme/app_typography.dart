import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';

/// Platform fonts are used until Inter font files are added.
abstract final class AppTypography {
  static TextTheme light() {
    return const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.primaryText,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: AppColors.primaryText),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.secondaryText),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      ),
    );
  }

  static TextTheme dark() {
    return light().apply(
      bodyColor: AppColors.darkPrimaryText,
      displayColor: AppColors.darkPrimaryText,
    );
  }
}
