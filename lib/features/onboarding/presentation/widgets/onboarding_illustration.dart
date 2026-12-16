import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Framed, rounded onboarding illustration loaded from the project assets.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({super.key, required this.imageAsset});

  final String imageAsset;

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      from: 18, 
    child :ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Image.asset(
                  imageAsset,
                  fit: BoxFit.contain,
                  cacheWidth: 760,
                  semanticLabel: 'رسم توضيحي لتقديم التطبيق',
                  frameBuilder:
                      (
                        BuildContext context,
                        Widget child,
                        int? frame,
                        bool wasSynchronouslyLoaded,
                      ) {
                        if (wasSynchronouslyLoaded) return child;
                        return AnimatedOpacity(
                          opacity: frame == null ? 0 : 1,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                          child: child,
                        );
                      },
                  errorBuilder:
                      (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) {
                        return const ColoredBox(
                          color: AppColors.surface,
                          child: Center(
                            child: Icon(
                              Icons.image_not_supported_rounded,
                              color: AppColors.subtle,
                              size: 36,
                            ),
                          ),
                        );
                      },
                ),
              )   
      // child: Center(
      //   child: ConstrainedBox(
      //     constraints: const BoxConstraints(maxWidth: 340),
      //     child: AspectRatio(
      //       aspectRatio: 1,
      //       child: Container(
      //         padding: const EdgeInsets.all(8),
      //         decoration: BoxDecoration(
      //           color: Colors.white,
      //           borderRadius: BorderRadius.circular(34),
      //           boxShadow: <BoxShadow>[
      //             BoxShadow(
      //               color: Colors.black.withValues(alpha: 0.18),
      //               blurRadius: 30,
      //               offset: const Offset(0, 16),
      //             ),
      //           ],
      //         ),
      //         child: 
      //       ),
      //     ),
      //   ),
      // ),
    );
  }
}
