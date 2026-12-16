import '../../../../core/utils/app_preferences.dart';

/// Persists that the welcome onboarding has been completed.
class OnboardingRepository {
  const OnboardingRepository(this._preferences);

  final AppPreferences _preferences;

  Future<void> markIntroSeen() => _preferences.setHasSeenIntro(true);
}
