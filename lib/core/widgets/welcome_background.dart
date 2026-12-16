import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Shared blue backdrop for the welcome flow (splash + onboarding).
class WelcomeBackground extends StatelessWidget {
  const WelcomeBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(gradient: AppColors.welcomeGradient),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -150,
            right: -110,
            child: _Glow(size: 340, opacity: 0.10),
          ),
          Positioned(
            bottom: -170,
            left: -110,
            child: _Glow(size: 360, opacity: 0.08),
          ),
          Positioned(
            top: 190,
            left: -80,
            child: _Glow(size: 200, opacity: 0.05),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              Colors.white.withValues(alpha: opacity),
              Colors.white.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
