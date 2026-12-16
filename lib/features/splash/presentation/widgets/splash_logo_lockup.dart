import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

/// Centered Daftar logo for the emerald splash screen.
///
/// The dark logo asset is recolored to a warm light cream using a [srcIn]
/// color filter, with a soft white blurred copy + radial halo behind it so it
/// stands out cleanly on the deep green background.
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
              height: 240,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  // Soft white radial halo behind the logo.
                  Container(
                    width: 240 + (t * 12),
                    height: 240 + (t * 12),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      // shape: BoxShape.circle,
                      // gradient: RadialGradient(
                      //   colors: <Color>[
                      //     Colors.white.withValues(alpha: 0.5 + (t * 0.05)),
                      //     Colors.white.withValues(alpha: 0.5),
                      //     Colors.transparent,
                      //   ],
                      //   stops: const <double>[0.0, 0.5, 1.0],
                      // ),
                    ),
                  ),
                  // Blurred white logo silhouette acting as a soft white shadow.
                  Transform.translate(
                    offset: const Offset(0, 6),
                    child: Opacity(
                      opacity: 0.62 + (t * 0.10),
                      child: ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(
                          sigmaX: 16,
                          sigmaY: 16,
                        ),
                        child: _recoloredLogo(Colors.white),
                      ),
                    ),
                  ),
                  Transform.scale(scale: 1.0 + (t * 0.012), child: child),
                ],
              ),
            );
          },
          child: _recoloredLogo(AppColors.splashCream),
        ),
      ),
    );
  }

  Widget _recoloredLogo(Color color) {
    return Image.asset(
      AppConstants.logoAsset,
      width: 190,
      height: 156,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'شعار دفتر',
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
        return Icon(Icons.auto_stories_rounded, size: 120, color: color);
      },
    );
  }
}
