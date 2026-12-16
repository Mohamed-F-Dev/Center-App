import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

/// Centered Daftar sticker logo for the emerald splash screen.
///
/// Uses the dedicated `splash_logo.png` asset only on the splash screen (the
/// original dark logo with teal nodes plus a thick white sticker outline and a
/// soft subtle shadow), with a gentle breathing white halo behind it.
class SplashLogoLockup extends StatefulWidget {
  const SplashLogoLockup({super.key});

  @override
  State<SplashLogoLockup> createState() => _SplashLogoLockupState();
}

class _SplashLogoLockupState extends State<SplashLogoLockup>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _breathe;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
    _breathe = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _entrance.dispose();
    _breathe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> fade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );
    final Animation<double> scale = Tween<double>(begin: 0.86, end: 1.0)
        .animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.0, 1.0, curve: Curves.easeOutBack),
          ),
        );

    return FadeTransition(
      opacity: fade,
      child: ScaleTransition(
        scale: scale,
        child: AnimatedBuilder(
          animation: _breathe,
          builder: (BuildContext context, Widget? child) {
            final double t = Curves.easeInOut.transform(_breathe.value);
            return SizedBox(
              width: 280,
              height: 250,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  // Soft white radial halo / simple shadow behind the sticker.
                  Container(
                    width: 236 + (t * 12),
                    height: 236 + (t * 12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: <Color>[
                          Colors.white.withValues(alpha: 0.16 + (t * 0.05)),
                          Colors.white.withValues(alpha: 0.055),
                          Colors.transparent,
                        ],
                        stops: const <double>[0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                  Transform.scale(scale: 1.0 + (t * 0.012), child: child),
                ],
              ),
            );
          },
          child: Image.asset(
            AppConstants.splashLogoAsset,
            width: 196,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            semanticLabel: 'شعار دفتر',
          ),
        ),
      ),
    );
  }
}
