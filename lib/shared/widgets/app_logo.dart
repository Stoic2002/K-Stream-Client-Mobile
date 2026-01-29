import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 120});

  @override
  Widget build(BuildContext context) {
    // Proportions based on size
    final double outerCircleSize = size;
    final double innerBoxSize = size * 0.75; // 96/128 approx
    final double iconSize = size * 0.375; // 48/128 approx
    final double borderRadius = size * 0.156; // 20/128 approx

    return Stack(
      alignment: Alignment.center,
      children: [
        // Subtle glow element
        Container(
          width: outerCircleSize,
          height: outerCircleSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withValues(alpha: 0.1),
          ),
        ),
        // Main Box
        Container(
          width: innerBoxSize,
          height: innerBoxSize,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.2),
                blurRadius: size * 0.2, // ~25 for 128
                offset: Offset(0, size * 0.08), // ~10 for 128
              ),
            ],
          ),
          child: Center(
            child: Icon(Icons.token, size: iconSize, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
