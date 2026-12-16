import '../../../../core/constants/storage_keys.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/utils/app_preferences.dart';
import '../../../../core/utils/connectivity_service.dart';
import '../../../../core/utils/local_cache.dart';
import '../models/splash_startup_result.dart';

/// Prepares the minimum app state needed before the first screen appears.
class SplashRepository {
  const SplashRepository(this._connectivity, this._preferences, this._cache);

  final ConnectivityService _connectivity;
  final AppPreferences _preferences;
  final LocalCache _cache;

  Future<SplashStartupResult> prepare() async {
    final bool isOnline = await _readConnectivity();
    final bool isFirstLaunch = !_preferences.hasSeenIntro;

    await _rememberBootstrap(isOnline: isOnline);

    return SplashStartupResult(
      // destination: isFirstLaunch ? AppRoutes.onboarding : AppRoutes.home,
      destination: AppRoutes.onboarding,
      isOnline: isOnline,
      isFirstLaunch: isFirstLaunch,
    );
  }

  Future<bool> _readConnectivity() async {
    try {
      return await _connectivity.isConnected;
    } on Exception {
      // A connectivity failure must never block the app from opening.
      return false;
    }
  }

  Future<void> _rememberBootstrap({required bool isOnline}) async {
    try {
      await _preferences.setLastKnownOnline(isOnline);
      await _cache.write(
        StorageKeys.lastLaunchAt,
        DateTime.now().toIso8601String(),
      );
    } on Exception {
      // Local flags are best-effort; startup continues without them.
    }
  }
}
