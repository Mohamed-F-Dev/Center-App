import 'package:flutter/material.dart';

/// Daftar brand palette, mirrored from the existing website design tokens.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF0F766E);
  static const Color primaryDark = Color(0xFF07545B);
  static const Color primaryStrong = Color(0xFF0B5F57);
  static const Color primaryLight = Color(0xFF16A6A0);
  static const Color primarySoft = Color(0xFFE4F0ED);

  // Supporting brand tones
  static const Color accent = Color(0xFF2E90FA);
  static const Color navy = Color(0xFF12384B);
  static const Color teal = Color(0xFF2E8C83);
  static const Color gold = Color(0xFFF2C15C);
  static const Color coral = Color(0xFFE77B60);
  static const Color mint = Color(0xFF55DED3);

  // Surfaces
  static const Color canvas = Color(0xFFFFFCF8);
  static const Color scaffold = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cream = Color(0xFFF8F4EB);
  static const Color border = Color(0xFFE4E7EC);
  static const Color borderSoft = Color(0xFFEEF1F5);

  // Text
  static const Color ink = Color(0xFF101828);
  static const Color body = Color(0xFF344054);
  static const Color muted = Color(0xFF667085);
  static const Color subtle = Color(0xFF98A2B3);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Semantic
  static const Color success = Color(0xFF12B76A);
  static const Color warning = Color(0xFFF79009);
  static const Color danger = Color(0xFFF04438);
  static const Color info = Color(0xFF2E90FA);
  static const Color dangerSoft = Color(0xFFFDECEB);
  static const Color warningSoft = Color(0xFFFFF4E0);

  // Welcome flow (onboarding), kept from the uploaded reference.
  static const Color welcomeBlue = Color(0xFF2B5CFF);
  static const Color welcomeBlueDeep = Color(0xFF1E45E8);
  static const Color welcomeBlueDark = Color(0xFF1736C9);
  static const Color welcomeMuted = Color(0xFFC7D4FF);

  static const LinearGradient welcomeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [welcomeBlue, welcomeBlueDeep, welcomeBlueDark],
    stops: [0.0, 0.58, 1.0],
  );

  // Mobile splash — close to the emerald green + cream emblem reference.
  static const Color splashGreen = Color(0xFF006B46);
  static const Color splashGreenLight = Color(0xFF0A7650);
  static const Color splashGreenDark = Color(0xFF004D35);
  static const Color splashGreenDeep = Color(0xFF003D2C);
  static const Color splashCream = Color(0xFFF0E4C8);
  static const Color splashCreamSoft = Color(0xFFE6D8B8);

  static const RadialGradient splashGradient = RadialGradient(
    center: Alignment(0, -0.08),
    radius: 1.05,
    colors: <Color>[splashGreenLight, splashGreen, splashGreenDark],
    stops: <double>[0.0, 0.52, 1.0],
  );
}
