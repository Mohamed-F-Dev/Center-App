import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../routing/app_routes.dart';

/// Fallback screen for unresolved named routes.
class UnknownRoutePage extends StatelessWidget {
  const UnknownRoutePage({super.key, this.routeName});

  final String? routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.link_off_rounded,
                    color: AppColors.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  AppStrings.unknownRouteTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  AppStrings.unknownRouteMessage,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                if (routeName != null) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(
                    routeName!,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.subtle,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context)
                      .pushNamedAndRemoveUntil(
                        AppRoutes.splash,
                        (Route<dynamic> route) => false,
                      ),
                  icon: const Icon(Icons.home_rounded, size: 18),
                  label: const Text(AppStrings.backToStart),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
