/// Result of the one-time splash bootstrap.
class SplashStartupResult {
  const SplashStartupResult({
    required this.destination,
    required this.isOnline,
    required this.isFirstLaunch,
  });

  final String destination;
  final bool isOnline;
  final bool isFirstLaunch;
}
