import 'package:flutter/material.dart';

/// Centralized color palette and theme configuration for the
/// Personal Finance Management System.
///
/// The mockups use a fresh "money green" palette with soft mint
/// backgrounds, dark green gradients on hero/header sections, and
/// clean white cards with rounded corners and subtle shadows.
class AppColors {
  AppColors._();

  // Primary green palette (from mockups)
  static const Color primaryDark = Color(0xFF1B7A3D); // deep green (gradient start)
  static const Color primary = Color(0xFF2FA84F); // main brand green
  static const Color primaryLight = Color(0xFF4CC26E); // lighter green (gradient end)
  static const Color accentMint = Color(0xFFE8F7EC); // pale mint background
  static const Color mintBackground = Color(0xFFF2FAF4); // app scaffold background

  // Status colors
  static const Color income = Color(0xFF2FA84F);
  static const Color expense = Color(0xFFE5484D);
  static const Color warning = Color(0xFFF5A623);

  // Neutrals
  static const Color textPrimary = Color(0xFF1A1F1C);
  static const Color textSecondary = Color(0xFF6B7570);
  static const Color textMuted = Color(0xFF9BA39E);
  static const Color border = Color(0xFFE3ECE6);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color inputFill = Color(0xFFF5F8F6);
  static const Color disabled = Color(0xFFBFD9C8);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary, primaryLight],
  );
}

class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Roboto';

  static const TextStyle heading1 = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    height: 1.2,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );

  static const TextStyle label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
    letterSpacing: 0.4,
  );

  static const TextStyle amountLarge = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.mintBackground,
      primaryColor: AppColors.primary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        background: AppColors.mintBackground,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: AppTextStyles.heading2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          elevation: 0,
        ),
      ),
      textTheme: const TextTheme(
        bodyMedium: AppTextStyles.body,
      ),
      fontFamily: fontFamilyFallback(),
    );
  }

  /// Falls back gracefully if a custom font isn't bundled with the project.
  static String? fontFamilyFallback() => null;
}
