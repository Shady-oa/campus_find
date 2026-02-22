import 'package:flutter/material.dart';

/// Central color constants for Campus Find.
/// All widgets must reference colors from here — never inline.
class AppColors {
  AppColors._();

  // ── Core palette ────────────────────────────────────────────────────────────
  static const Color background = Color(0xFFFFFFFF); // Pure White
  static const Color textPrimary = Color(0xFF000000); // Pure Black
  static const Color textSecondary = Color(0xFF6B7280); // Grey
  static const Color textTertiary = Color(0xFF9CA3AF);

  // ── Accent (Blue) ────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF2563EB); // Modern Blue
  static const Color primaryLight = Color(0xFFDBEAFE);
  static const Color primaryDark = Color(0xFF1D4ED8);

  // ── Destructive / Alert (Red) ────────────────────────────────────────────────
  static const Color danger = Color(0xFFDC2626); // Modern Red
  static const Color dangerLight = Color(0xFFFEE2E2);

  // ── Status colors ────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFEF3C7);

  // ── Surface / UI chrome ──────────────────────────────────────────────────────
  static const Color surface = Color(0xFFF9FAFB);
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFF3F4F6);

  // ── Chat bubbles ─────────────────────────────────────────────────────────────
  static const Color chatBubbleSelf = Color(0xFF2563EB);
  static const Color chatBubbleOther = Color(0xFFF3F4F6);

  // ── Overlay ──────────────────────────────────────────────────────────────────
  static const Color darkOverlay = Color(0x99000000);
  static const Color lightOverlay = Color(0x33000000);

  // ── Tag chip backgrounds ─────────────────────────────────────────────────────
  static const Color lostTag = Color(0xFFFEE2E2);
  static const Color lostTagText = Color(0xFFDC2626);
  static const Color foundTag = Color(0xFFDBEAFE);
  static const Color foundTagText = Color(0xFF2563EB);
}
