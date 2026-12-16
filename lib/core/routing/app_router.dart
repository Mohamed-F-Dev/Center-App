import 'package:flutter/material.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/student/presentation/pages/student_shell_page.dart';
import '../../features/teacher/presentation/pages/teacher_shell_page.dart';
import '../constants/app_constants.dart';
import '../widgets/unknown_route_page.dart';
import 'app_routes.dart';
import 'route_arguments.dart';

/// Central route resolver. Keeps route names in [AppRoutes] and only reads
/// typed arguments, falling back safely when arguments are missing or invalid.
class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return switch (settings.name) {
      AppRoutes.splash => _page(settings, const SplashPage()),
      AppRoutes.onboarding => _page(settings, const OnboardingPage()),
      AppRoutes.login => _page(settings, const LoginPage()),
      AppRoutes.home => _page(
        settings,
        HomePage(
          arguments:
              _argumentOf<HomeRouteArguments>(settings.arguments) ??
              const HomeRouteArguments(),
        ),
      ),
      AppRoutes.teacherHome => _page(settings, const TeacherShellPage()),
      AppRoutes.studentHome => _page(settings, const StudentShellPage()),
      _ => _page(settings, UnknownRoutePage(routeName: settings.name)),
    };
  }

  static Route<dynamic> _page(RouteSettings settings, Widget child) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: AppConstants.routeTransitionDuration,
      reverseTransitionDuration: AppConstants.routeTransitionDuration,
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final Animation<double> curved = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );
  }

  static T? _argumentOf<T>(Object? arguments) =>
      arguments is T ? arguments : null;
}
