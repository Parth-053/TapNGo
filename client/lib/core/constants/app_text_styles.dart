import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String _fontFamily = 'Poppins';

  // ── Display ────────────────────────────────────────────────────────────
  static const TextStyle displayLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 32, fontWeight: FontWeight.w800,
    color: AppColors.textPrimaryLight, letterSpacing: -0.5,
  );
  static const TextStyle displayMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 26, fontWeight: FontWeight.w700,
    color: AppColors.textPrimaryLight, letterSpacing: -0.3,
  );

  // ── Headings ──────────────────────────────────────────────────────────
  static const TextStyle h1 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 24, fontWeight: FontWeight.w700,
    color: AppColors.textPrimaryLight,
  );
  static const TextStyle h2 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 20, fontWeight: FontWeight.w700,
    color: AppColors.textPrimaryLight,
  );
  static const TextStyle h3 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18, fontWeight: FontWeight.w600,
    color: AppColors.textPrimaryLight,
  );
  static const TextStyle h4 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16, fontWeight: FontWeight.w600,
    color: AppColors.textPrimaryLight,
  );

  // ── Body ──────────────────────────────────────────────────────────────
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16, fontWeight: FontWeight.w400,
    color: AppColors.textPrimaryLight, height: 1.5,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14, fontWeight: FontWeight.w400,
    color: AppColors.textPrimaryLight, height: 1.5,
  );
  static const TextStyle bodySmall = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12, fontWeight: FontWeight.w400,
    color: AppColors.textSecondaryLight, height: 1.4,
  );

  // ── Labels ────────────────────────────────────────────────────────────
  static const TextStyle labelLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14, fontWeight: FontWeight.w600,
    color: AppColors.textPrimaryLight,
  );
  static const TextStyle labelMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12, fontWeight: FontWeight.w600,
    color: AppColors.textSecondaryLight,
  );
  static const TextStyle labelSmall = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10, fontWeight: FontWeight.w600,
    color: AppColors.textSecondaryLight, letterSpacing: 0.5,
  );

  // ── Button ────────────────────────────────────────────────────────────
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16, fontWeight: FontWeight.w700,
    color: Colors.white, letterSpacing: 0.5,
  );
  static const TextStyle buttonMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14, fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  // ── Chat ──────────────────────────────────────────────────────────────
  static const TextStyle chatUser = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14, fontWeight: FontWeight.w400,
    color: Colors.white, height: 1.5,
  );
  static const TextStyle chatAI = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14, fontWeight: FontWeight.w400,
    color: AppColors.textPrimaryLight, height: 1.5,
  );

  // ── Caption ───────────────────────────────────────────────────────────
  static const TextStyle caption = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11, fontWeight: FontWeight.w400,
    color: AppColors.textSecondaryLight,
  );
  static const TextStyle overline = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10, fontWeight: FontWeight.w600,
    color: AppColors.textSecondaryLight,
    letterSpacing: 1.2,
  );
}