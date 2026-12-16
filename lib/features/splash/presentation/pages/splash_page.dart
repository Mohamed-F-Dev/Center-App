import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/route_arguments.dart';
import '../../../../injection_container.dart';
import '../cubit/splash_cubit.dart';
import '../cubit/splash_state.dart';
import '../widgets/splash_background.dart';
import '../widgets/splash_logo_lockup.dart';
import '../widgets/splash_status.dart';

/// Minimal emerald splash screen with a centered cream geometric emblem,
/// styled after the supplied reference image.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SplashCubit>(
      create: (BuildContext context) => sl<SplashCubit>()..initialize(),
      child: const _SplashView(),
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listenWhen: (SplashState previous, SplashState current) =>
          current.isReady && previous.status != SplashStatus.ready,
      listener: (BuildContext context, SplashState state) =>
          _goToNext(context, state),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.splashGreen,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: const PopScope(
          canPop: false,
          child: Scaffold(
            backgroundColor: AppColors.splashGreen,
            body: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                SplashBackground(),
                SafeArea(
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      Center(child: SplashLogoLockup()),
                      // Hidden while loading; shows the Arabic retry card on error.
                      Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: SplashStatusView(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _goToNext(BuildContext context, SplashState state) {
    final String destination = state.destination ?? AppRoutes.home;
    final Object? arguments = destination == AppRoutes.home
        ? HomeRouteArguments(isOnline: state.isOnline)
        : null;

    Navigator.of(context)
        .pushReplacementNamed(destination, arguments: arguments);
  }
}
