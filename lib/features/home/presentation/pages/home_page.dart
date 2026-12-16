import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/route_arguments.dart';
import '../../../../core/widgets/brand_logo.dart';

/// Lightweight landing placeholder after splash, until the main sections land.
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.arguments = const HomeRouteArguments()});

  final HomeRouteArguments arguments;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const BrandLogo(size: 84, radius: 24, shadow: false),
                  const SizedBox(height: 22),
                  const _HomeBadge(),
                  const SizedBox(height: 14),
                  Text(
                    AppStrings.homeWelcome,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.homeSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  _ConnectionBadge(isOnline: arguments.isOnline),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: () =>
                        Navigator.of(context)
                            .pushReplacementNamed(AppRoutes.splash),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text(AppStrings.restartSplash),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppStrings.copyright,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.subtle),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeBadge extends StatelessWidget {
  const _HomeBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: const Text(
        AppStrings.homeBadge,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryStrong,
        ),
      ),
    );
  }
}

class _ConnectionBadge extends StatelessWidget {
  const _ConnectionBadge({required this.isOnline});

  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final Color foreground = isOnline
        ? AppColors.primaryStrong
        : AppColors.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isOnline ? AppColors.primarySoft : AppColors.warningSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
            size: 16,
            color: foreground,
          ),
          const SizedBox(width: 8),
          Text(
            isOnline ? AppStrings.onlineMessage : AppStrings.offlineMessage,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
