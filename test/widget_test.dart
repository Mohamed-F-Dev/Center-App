import 'package:academy_management_system/core/constants/app_colors.dart';
import 'package:academy_management_system/core/constants/app_theme.dart';
import 'package:academy_management_system/core/routing/app_router.dart';
import 'package:academy_management_system/core/routing/app_routes.dart';
import 'package:academy_management_system/features/auth/data/models/auth_user.dart';
import 'package:academy_management_system/features/onboarding/presentation/onboarding_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('brand theme', () {
    test('uses Cairo and the brand primary color', () {
      final ThemeData theme = AppTheme.light;

      expect(AppTheme.fontFamily, 'Cairo');
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.scaffoldBackgroundColor, AppColors.canvas);
    });
  });

  group('router', () {
    test('resolves known routes', () {
      expect(
        AppRouter.onGenerateRoute(const RouteSettings(name: AppRoutes.splash)),
        isA<Route<dynamic>>(),
      );
      expect(
        AppRouter.onGenerateRoute(
          const RouteSettings(name: AppRoutes.onboarding),
        ),
        isA<Route<dynamic>>(),
      );
      expect(
        AppRouter.onGenerateRoute(const RouteSettings(name: AppRoutes.login)),
        isA<Route<dynamic>>(),
      );
      expect(
        AppRouter.onGenerateRoute(const RouteSettings(name: AppRoutes.home)),
        isA<Route<dynamic>>(),
      );
    });

    test('falls back to the unknown-route page', () {
      final Route<dynamic> route = AppRouter.onGenerateRoute(
        const RouteSettings(name: '/missing'),
      );

      expect(route, isA<Route<dynamic>>());
    });
  });

  group('onboarding content', () {
    test('has three Arabic pages with titles and subtitles', () {
      expect(OnboardingContent.pages, hasLength(3));
      for (final OnboardingContent page in OnboardingContent.pages) {
        expect(page.title.trim(), isNotEmpty);
        expect(page.subtitle.trim(), isNotEmpty);
      }
    });
  });

  group('auth roles', () {
    test('maps teacher and parent/student profiles from Firestore', () {
      expect(AuthRole.fromFirestore('teacher'), AuthRole.teacher);
      expect(AuthRole.fromFirestore('student'), AuthRole.student);
      expect(AuthRole.fromFirestore('parent'), AuthRole.student);
      expect(AuthRole.fromFirestore('admin'), isNull);
      expect(AuthRole.fromStored('teacher'), AuthRole.teacher);
      expect(AuthRole.fromStored('student'), AuthRole.student);
      expect(AuthRole.fromStored(''), isNull);
    });
  });
}
