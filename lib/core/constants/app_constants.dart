import 'package:flutter/material.dart';

/// Core, compile-time application constants.
///
/// Brand values come from the existing Daftar website / Flutter project so the
/// app keeps the same identity everywhere.
class AppConstants {
  AppConstants._();

  static const String appNameAr = 'دفتر';
  static const String appNameEn = 'Daftar';
  static const String appTagline = 'منصة إدارة السنترات التعليمية';
  static const String appVersion = '1.0.0';

  static const String logoAsset = 'assets/images/app_logo.png';

  /// Sticker-style splash-only logo (thick white outline + soft shadow).
  static const String splashLogoAsset = 'assets/images/splash_logo.png';

  // Onboarding illustrations
  static const String onboardingStudentsAsset =
      'assets/images/onboarding_students.png';
  static const String onboardingScheduleAsset =
      'assets/images/onboarding_schedule.png';
  static const String onboardingManagementAsset =
      'assets/images/onboarding_management.png';

  static const String supportEmail = 'support@daftar.app';
  static const String supportPhone = '+20 2 2736 1840';
  static const String websiteUrl = 'https://daftar.app';

  static const Locale appLocale = Locale('ar');

  static const Duration splashMinimumDuration = Duration(milliseconds: 2000);
  static const Duration routeTransitionDuration = Duration(milliseconds: 320);
}
