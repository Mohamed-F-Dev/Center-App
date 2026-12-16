/// Keys used by GetStorage (light flags) and Hive (structured cache).
class StorageKeys {
  StorageKeys._();

  /// Hive box that holds structured, offline-friendly data.
  static const String cacheBox = 'daftar_cache';

  // GetStorage flags
  static const String hasSeenIntro = 'has_seen_intro';
  static const String lastKnownOnline = 'last_known_online';
  static const String preferredTheme = 'preferred_theme';
  static const String savedLocale = 'saved_locale';
  static const String savedLoginEmail = 'saved_login_email';
  static const String savedLoginRole = 'saved_login_role';

  // Hive entries
  static const String lastLaunchAt = 'last_launch_at';
}
