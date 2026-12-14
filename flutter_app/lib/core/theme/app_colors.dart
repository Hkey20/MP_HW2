import 'package:flutter/material.dart';

/// Unified Semantic Color Tokens extracted from CampusLife_inspect.figcraft
/// (Page 02 — Design System Master Spec, Light & Dark Verified)
abstract final class AppColors {
  // Light Surfaces & Backgrounds
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightOnBackground = Color(0xFF0F172A);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightOnSurface = Color(0xFF0F172A);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightOnSurfaceVariant = Color(0xFF475569);
  static const Color lightContainerLowest = Color(0xFFFFFFFF);
  static const Color lightContainerLow = Color(0xFFF8FAFC);
  static const Color lightContainer = Color(0xFFFFFFFF);
  static const Color lightContainerHigh = Color(0xFFF1F5F9);
  static const Color lightContainerHighest = Color(0xFFE2E8F0);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightScrim = Color(0x80000000);

  // Dark Surfaces & Backgrounds
  static const Color darkBackground = Color(0xFF10141D);
  static const Color darkOnBackground = Color(0xFFF1F5F9);
  static const Color darkSurface = Color(0xFF171E2A);
  static const Color darkOnSurface = Color(0xFFF1F5F9);
  static const Color darkSurfaceVariant = Color(0xFF202A39);
  static const Color darkOnSurfaceVariant = Color(0xFFAAB6C5);
  static const Color darkContainerLowest = Color(0xFF0C0F16);
  static const Color darkContainerLow = Color(0xFF1B2330);
  static const Color darkContainer = Color(0xFF202A39);
  static const Color darkContainerHigh = Color(0xFF293548);
  static const Color darkContainerHighest = Color(0xFF334158);
  static const Color darkBorder = Color(0xFF293548);
  static const Color darkScrim = Color(0xB3000000);

  // Brand Accents
  static const Color primaryLight = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF8AB4F8);
  static const Color onPrimaryLight = Color(0xFFFFFFFF);
  static const Color onPrimaryDark = Color(0xFF0B1F44);

  // Semantic Academic Status Tokens
  static const Color overdueLight = Color(0xFFDC2626);
  static const Color overdueDark = Color(0xFFF87171);
  static const Color overdueBgLight = Color(0xFFFEF2F2);
  static const Color overdueBgDark = Color(0xFF3A1A1E);

  static const Color extendedLight = Color(0xFFD97706);
  static const Color extendedDark = Color(0xFFFBBF24);
  static const Color extendedBgLight = Color(0xFFFFFBEB);
  static const Color extendedBgDark = Color(0xFF352813);

  static const Color completedLight = Color(0xFF059669);
  static const Color completedDark = Color(0xFF34D399);
  static const Color completedBgLight = Color(0xFFECFDF5);
  static const Color completedBgDark = Color(0xFF132E25);

  static const Color inProgressLight = Color(0xFF2563EB);
  static const Color inProgressDark = Color(0xFF8AB4F8);

  // Course Palette Presets
  static const List<Color> courseAccents = [
    Color(0xFF2563EB),
    Color(0xFF0D9488),
    Color(0xFF7C3AED),
    Color(0xFFD97706),
    Color(0xFFE11D48),
    Color(0xFF0284C7),
  ];
}
