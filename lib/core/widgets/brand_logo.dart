import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

/// The shared Daftar logo mark inside a clean white tile.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 88,
    this.padding = 16,
    this.radius = 26,
    this.backgroundColor = AppColors.surface,
    this.shadow = true,
  });

  final double size;
  final double padding;
  final double radius;
  final Color backgroundColor;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow
            ? <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: Image.asset(
        AppConstants.logoAsset,
        fit: BoxFit.contain,
        semanticLabel: 'شعار دفتر',
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Text(
            'د',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
