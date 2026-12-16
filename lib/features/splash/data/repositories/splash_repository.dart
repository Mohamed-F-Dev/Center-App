import '../../../../core/constants/storage_keys.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/utils/app_preferences.dart';
import '../../../../core/utils/connectivity_service.dart';
import '../../../../core/utils/local_cache.dart';
import '../../../auth/data/models/auth_user.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../models/splash_startup_result.dart';

/// Prepares the minimum app state needed before the first screen appears.
class SplashRepository {
  const SplashRepository(
    this._connectivity,
    this._preferences,
    this._cache,
    this._authRepository,
  );

  final ConnectivityService _connectivity;
  final AppPreferences _preferences;
  final LocalCache _cache;
  final AuthRepository _authRepository;

  Future<SplashStartupResult> prepare() async {
    final bool isOnline = await _readConnectivity();
    final bool isFirstLaunch = !_preferences.hasSeenIntro;

    await _rememberBootstrap(isOnline: isOnline);

    final String destination;
    if (isFirstLaunch) {
      destination = AppRoutes.onboarding;
    } else {
      destination = await _resolveSignedInDestination();
    }

    return SplashStartupResult(
      destination: destination,
      isOnline: isOnline,
      isFirstLaunch: isFirstLaunch,
    );
  }

  /// Existing Firebase sessions go straight to the role home; expired or
  /// invalid ones land on the login screen.
  Future<String> _resolveSignedInDestination() async {
    try {
      final AuthUser? user = await _authRepository.restoreSession();
      if (user == null) return AppRoutes.login;
      return user.role == AuthRole.teacher
          ? AppRoutes.teacherHome
          : AppRoutes.studentHome;
    } catch (_) {
      return AppRoutes.login;
    }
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
