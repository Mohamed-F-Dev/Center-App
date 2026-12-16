import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../cubit/onboarding_cubit.dart';
import '../cubit/onboarding_state.dart';
import '../onboarding_content.dart';
import 'onboarding_dots.dart';

/// Dots and the white pill action at the bottom of the onboarding screen.
class OnboardingControls extends StatelessWidget {
  const OnboardingControls({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      child: BlocBuilder<OnboardingCubit, OnboardingState>(
        buildWhen: (OnboardingState previous, OnboardingState current) =>
            previous.index != current.index ||
            previous.status != current.status,
        builder: (BuildContext context, OnboardingState state) {
          final bool isLast = state.index == OnboardingContent.pages.length - 1;

          return Column(
            children: <Widget>[
              OnboardingDots(
                currentIndex: state.index,
                count: OnboardingContent.pages.length,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: state.isCompleting ? null : onNext,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.welcomeBlueDeep,
                    disabledBackgroundColor: Colors.white.withValues(
                      alpha: 0.55,
                    ),
                    disabledForegroundColor: AppColors.welcomeBlueDeep,
                    shape: const StadiumBorder(),
                    elevation: 0,
                    textStyle: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: state.isCompleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.welcomeBlueDeep,
                          ),
                        )
                      : AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            isLast
                                ? AppStrings.onboardingStart
                                : AppStrings.onboardingNext,
                            key: ValueKey<bool>(isLast),
                          ),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
