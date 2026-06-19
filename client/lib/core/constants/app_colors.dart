import 'package:flutter/material.dart';

/// TapNGo Brand Colors — extracted from logo
/// Gradient: Deep Navy #0D2553 → Royal Blue #1565C0 → Teal #00C4B8
class AppColors {
  AppColors._();

  // ── Primary Brand Colors ────────────────────────────────────────────────
  static const Color primaryNavy    = Color(0xFF0D2553); // Logo dark base
  static const Color primaryBlue    = Color(0xFF1565C0); // Logo mid blue
  static const Color primaryTeal    = Color(0xFF00C4B8); // Logo teal accent
  static const Color primaryCyan    = Color(0xFF00ACC1); // Logo cyan

  // ── Gradient (matches logo exactly) ─────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryNavy, primaryBlue, primaryTeal],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient blueToTeal = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryBlue, primaryTeal],
  );

  static const LinearGradient navyToBlue = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryNavy, primaryBlue],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A3A8F), Color(0xFF0097A7)],
  );

  // ── Light Theme Backgrounds ──────────────────────────────────────────────
  static const Color backgroundLight   = Color(0xFFF0F4FF);
  static const Color surfaceLight      = Color(0xFFFFFFFF);
  static const Color cardLight         = Color(0xFFFFFFFF);
  static const Color inputFillLight    = Color(0xFFF5F7FA);

  // ── Dark Theme Backgrounds ───────────────────────────────────────────────
  static const Color backgroundDark    = Color(0xFF070F1E);
  static const Color surfaceDark       = Color(0xFF0D1B33);
  static const Color cardDark          = Color(0xFF122040);
  static const Color inputFillDark     = Color(0xFF1A2B47);

  // ── Text Colors ──────────────────────────────────────────────────────────
  static const Color textPrimaryLight  = Color(0xFF0D2553);
  static const Color textSecondaryLight= Color(0xFF546E7A);
  static const Color textHintLight     = Color(0xFF90A4AE);
  static const Color textPrimaryDark   = Color(0xFFE8F0FF);
  static const Color textSecondaryDark = Color(0xFF90A4AE);

  // ── Status Colors ────────────────────────────────────────────────────────
  static const Color success      = Color(0xFF00C853);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning      = Color(0xFFFF9800);
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color error        = Color(0xFFF44336);
  static const Color errorLight   = Color(0xFFFFEBEE);
  static const Color info         = Color(0xFF2196F3);
  static const Color infoLight    = Color(0xFFE3F2FD);

  // ── Seat Colors ──────────────────────────────────────────────────────────
  static const Color seatAvailable = Color(0xFF00C4B8);
  static const Color seatBooked    = Color(0xFF90A4AE);
  static const Color seatSelected  = Color(0xFF1565C0);
  static const Color seatLadies    = Color(0xFFE91E8C);
  static const Color seatBlocked   = Color(0xFFECEFF1);

  // ── Chat Colors ──────────────────────────────────────────────────────────
  static const Color userBubble    = Color(0xFF1565C0);
  static const Color aiBubble      = Color(0xFFF0F4FF);
  static const Color aiBubbleDark  = Color(0xFF122040);

  // ── Border & Divider ─────────────────────────────────────────────────────
  static const Color borderLight   = Color(0xFFE3EAF5);
  static const Color borderDark    = Color(0xFF1E3055);
  static const Color dividerLight  = Color(0xFFF0F4FF);
  static const Color dividerDark   = Color(0xFF1A2B47);

  // ── Shimmer Colors ───────────────────────────────────────────────────────
  static const Color shimmerBase      = Color(0xFFE8EFF8);
  static const Color shimmerHighlight = Color(0xFFF5F8FF);
}