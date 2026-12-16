import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';

/// The Arabic skip action shown at the top of the onboarding screen.
class OnboardingBrandBar extends StatelessWidget {
  const OnboardingBrandBar({super.key, required this.onSkip});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Spacer(),
        TextButton(
          onPressed: onSkip,
          style: TextButton.styleFrom(
            foregroundColor: Colors.white.withValues(alpha: 0.72),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: const Size(48, 44),
            tapTargetSize: MaterialTapTargetSize.padded,
            textStyle: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const Text(AppStrings.onboardingSkip),
        ),
      ],
    );
  }
}
