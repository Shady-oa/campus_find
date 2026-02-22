import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography system for Campus Find.
/// All text must use styles defined here.
class AppTypography {
  AppTypography._();

  // ── Base font ────────────────────────────────────────────────────────────────
  static TextStyle _base({
    required double size,
    required FontWeight weight,
    Color color = AppColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.urbanist(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  // ── Headlines ────────────────────────────────────────────────────────────────
  static TextStyle get h1 => _base(size: 32, weight: FontWeight.w800, height: 1.2);
  static TextStyle get h2 => _base(size: 28, weight: FontWeight.w700, height: 1.25);
  static TextStyle get h3 => _base(size: 24, weight: FontWeight.w700, height: 1.3);

  // ── Section titles ───────────────────────────────────────────────────────────
  static TextStyle get sectionTitle => _base(size: 20, weight: FontWeight.w700);
  static TextStyle get subsectionTitle => _base(size: 18, weight: FontWeight.w600);

  // ── Body ─────────────────────────────────────────────────────────────────────
  static TextStyle get bodyLarge => _base(size: 16, weight: FontWeight.w500, height: 1.5);
  static TextStyle get bodyMedium => _base(size: 14, weight: FontWeight.w400, height: 1.5);
  static TextStyle get bodySmall => _base(size: 12, weight: FontWeight.w400, height: 1.4);

  // ── Captions ─────────────────────────────────────────────────────────────────
  static TextStyle get caption => _base(
        size: 12,
        weight: FontWeight.w500,
        color: AppColors.textSecondary,
      );

  // ── Buttons ──────────────────────────────────────────────────────────────────
  static TextStyle get buttonLarge => _base(
        size: 16,
        weight: FontWeight.w700,
        letterSpacing: 0.3,
      );
  static TextStyle get buttonMedium => _base(
        size: 14,
        weight: FontWeight.w600,
        letterSpacing: 0.2,
      );

  // ── Labels / chips ───────────────────────────────────────────────────────────
  static TextStyle get label => _base(size: 12, weight: FontWeight.w600);
  static TextStyle get overline => _base(
        size: 12,
        weight: FontWeight.w700,
        letterSpacing: 1.2,
        color: AppColors.textSecondary,
      );

  // ── Helpers ──────────────────────────────────────────────────────────────────
  static TextStyle withColor(TextStyle style, Color color) =>
      style.copyWith(color: color);
}
