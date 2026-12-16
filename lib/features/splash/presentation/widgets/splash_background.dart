import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Minimal emerald-green backdrop inspired by the supplied mobile splash
/// reference: a soft radial green gradient, a subtle vignette and a very light
/// matte grain so the surface feels premium without adding any visual noise.
class SplashBackground extends StatelessWidget {
  const SplashBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.splashGradient),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Soft lighter halo behind the centered emblem.
          Center(
            child: Container(
              width: 330,
              height: 330,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    Colors.white.withValues(alpha: 0.055),
                    Colors.white.withValues(alpha: 0.018),
                    Colors.transparent,
                  ],
                  stops: const <double>[0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _SplashGrainPainter()),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.08,
                    colors: <Color>[
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.20),
                    ],
                    stops: const <double>[0.0, 0.62, 1.0],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Very subtle matte grain (deterministic, no per-frame cost).
class _SplashGrainPainter extends CustomPainter {
  const _SplashGrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random random = math.Random(17);
    final Paint paint = Paint()..style = PaintingStyle.fill;
    const int grains = 520;

    for (int i = 0; i < grains; i += 1) {
      final Offset point = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final bool light = random.nextBool();
      final double alpha = 0.010 + (random.nextDouble() * 0.026);
      paint.color = (light ? Colors.white : Colors.black).withValues(
        alpha: alpha,
      );
      canvas.drawCircle(point, 0.55 + (random.nextDouble() * 0.85), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashGrainPainter oldDelegate) => false;
}
