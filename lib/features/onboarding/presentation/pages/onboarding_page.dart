import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../injection_container.dart';
import '../../../splash/presentation/widgets/splash_background.dart';
import '../cubit/onboarding_cubit.dart';
import '../cubit/onboarding_state.dart';
import '../onboarding_content.dart';
import '../widgets/onboarding_brand_bar.dart';
import '../widgets/onboarding_controls.dart';
import '../widgets/onboarding_slide.dart';

/// First-launch onboarding carousel.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OnboardingCubit>(
      create: (BuildContext context) => sl<OnboardingCubit>(),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _skip() => context.read<OnboardingCubit>().complete();

  void _goNext() {
    final OnboardingCubit cubit = context.read<OnboardingCubit>();
    final int lastIndex = OnboardingContent.pages.length - 1;

    if (cubit.state.index >= lastIndex) {
      cubit.complete();
      return;
    }

    final int nextIndex = cubit.state.index + 1;
    _controller.animateToPage(
      nextIndex,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
    cubit.pageChanged(nextIndex);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (OnboardingState previous, OnboardingState current) =>
          (current.isCompleted && !previous.isCompleted) ||
          (current.errorMessage != null &&
              current.errorMessage != previous.errorMessage),
      listener: (BuildContext context, OnboardingState state) {
        if (state.isCompleted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.login);
          return;
        }

        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.splashGreen,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: AppColors.splashGreen,
          body: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              const SplashBackground(),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                          child: OnboardingBrandBar(onSkip: _skip),
                        ),
                        Expanded(
                          child: PageView.builder(
                            controller: _controller,
                            itemCount: OnboardingContent.pages.length,
                            onPageChanged: (int index) => context
                                .read<OnboardingCubit>()
                                .pageChanged(index),
                            itemBuilder: (BuildContext context, int index) {
                              return OnboardingSlide(
                                content: OnboardingContent.pages[index],
                              );
                            },
                          ),
                        ),
                        OnboardingControls(onNext: _goNext),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
