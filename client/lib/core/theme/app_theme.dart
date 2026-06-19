import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

class AppTheme {
  AppTheme._();

  // ── Light Theme ──────────────────────────────────────────────────────────
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Poppins',
    colorScheme: const ColorScheme.light(
      primary:      AppColors.primaryBlue,
      secondary:    AppColors.primaryTeal,
      surface:      AppColors.surfaceLight,
      error:        AppColors.error,
      onPrimary:    Colors.white,
      onSecondary:  Colors.white,
      onSurface:    AppColors.textPrimaryLight,
    ),
    scaffoldBackgroundColor: AppColors.backgroundLight,
    appBarTheme: AppBarTheme(
      backgroundColor:  Colors.transparent,
      elevation:        0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle:   AppTextStyles.h3.copyWith(color: AppColors.textPrimaryLight),
      iconTheme:        const IconThemeData(color: AppColors.primaryNavy),
    ),
    cardTheme: CardThemeData(
      color:       AppColors.cardLight,
      elevation:   0,
      shape:       RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderLight, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor:  AppColors.primaryBlue,
        foregroundColor:  Colors.white,
        textStyle:        AppTextStyles.buttonLarge,
        shape:            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding:          const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        elevation:        0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor:  AppColors.primaryBlue,
        textStyle:        AppTextStyles.buttonMedium.copyWith(color: AppColors.primaryBlue),
        shape:            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side:             const BorderSide(color: AppColors.primaryBlue, width: 1.5),
        padding:          const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryBlue,
        textStyle: AppTextStyles.labelLarge.copyWith(color: AppColors.primaryBlue),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled:            true,
      fillColor:         AppColors.inputFillLight,
      border:            OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:   BorderSide.none,
      ),
      enabledBorder:     OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:   const BorderSide(color: AppColors.borderLight, width: 1),
      ),
      focusedBorder:     OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:   const BorderSide(color: AppColors.primaryBlue, width: 2),
      ),
      errorBorder:       OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:   const BorderSide(color: AppColors.error, width: 1),
      ),
      contentPadding:    const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle:         AppTextStyles.bodyMedium.copyWith(color: AppColors.textHintLight),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor:      Colors.white,
      selectedItemColor:    AppColors.primaryBlue,
      unselectedItemColor:  AppColors.textSecondaryLight,
      type:                 BottomNavigationBarType.fixed,
      elevation:            0,
      selectedLabelStyle:   TextStyle(fontFamily: 'Poppins', fontSize: 11, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontFamily: 'Poppins', fontSize: 11),
    ),
    chipTheme: ChipThemeData(
      backgroundColor:     AppColors.inputFillLight,
      selectedColor:       AppColors.primaryBlue.withValues(alpha: 0.12),
      labelStyle:          AppTextStyles.labelMedium,
      side:                const BorderSide(color: AppColors.borderLight),
      shape:               RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding:             const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    dividerTheme: const DividerThemeData(
      color:     AppColors.borderLight,
      thickness: 1,
      space:     1,
    ),
    textTheme: const TextTheme(
      displayLarge:  AppTextStyles.displayLarge,
      displayMedium: AppTextStyles.displayMedium,
      headlineLarge: AppTextStyles.h1,
      headlineMedium:AppTextStyles.h2,
      headlineSmall: AppTextStyles.h3,
      titleLarge:    AppTextStyles.h4,
      bodyLarge:     AppTextStyles.bodyLarge,
      bodyMedium:    AppTextStyles.bodyMedium,
      bodySmall:     AppTextStyles.bodySmall,
      labelLarge:    AppTextStyles.labelLarge,
      labelMedium:   AppTextStyles.labelMedium,
    ),
  );

  // ── Dark Theme ───────────────────────────────────────────────────────────
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Poppins',
    colorScheme: const ColorScheme.dark(
      primary:      AppColors.primaryTeal,
      secondary:    AppColors.primaryBlue,
      surface:      AppColors.surfaceDark,
      error:        AppColors.error,
      onPrimary:    Colors.white,
      onSecondary:  Colors.white,
      onSurface:    AppColors.textPrimaryDark,
    ),
    scaffoldBackgroundColor: AppColors.backgroundDark,
    appBarTheme: AppBarTheme(
      backgroundColor:  Colors.transparent,
      elevation:        0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle:   AppTextStyles.h3.copyWith(color: AppColors.textPrimaryDark),
      iconTheme:        const IconThemeData(color: AppColors.primaryTeal),
    ),
    cardTheme: CardThemeData(
      color:    AppColors.cardDark,
      elevation:0,
      shape:    RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderDark, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryTeal,
        foregroundColor: Colors.white,
        textStyle:       AppTextStyles.buttonLarge,
        shape:           RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding:         const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        elevation:       0,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled:        true,
      fillColor:     AppColors.inputFillDark,
      border:        OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:   BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:   const BorderSide(color: AppColors.borderDark, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:   const BorderSide(color: AppColors.primaryTeal, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle:      AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondaryDark),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor:      AppColors.surfaceDark,
      selectedItemColor:    AppColors.primaryTeal,
      unselectedItemColor:  AppColors.textSecondaryDark,
      type:                 BottomNavigationBarType.fixed,
      elevation:            0,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.borderDark, thickness: 1, space: 1,
    ),
  );
}
