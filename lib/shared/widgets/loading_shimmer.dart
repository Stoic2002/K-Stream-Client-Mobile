import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';

/// Loading shimmer widget for skeleton loading states
class LoadingShimmer extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const LoadingShimmer({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = AppConstants.borderRadius,
  });

  /// Create a rectangular shimmer
  factory LoadingShimmer.rectangle({
    required double width,
    required double height,
    double borderRadius = AppConstants.borderRadius,
  }) {
    return LoadingShimmer(
      width: width,
      height: height,
      borderRadius: borderRadius,
    );
  }

  /// Create a circular shimmer
  factory LoadingShimmer.circle({required double size}) {
    return LoadingShimmer(width: size, height: size, borderRadius: size / 2);
  }

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceElevated,
      highlightColor: AppColors.border,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// Card shimmer for drama cards
class DramaCardShimmer extends StatelessWidget {
  const DramaCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LoadingShimmer.rectangle(
          width: double.infinity,
          height: 180,
          borderRadius: AppConstants.borderRadius,
        ),
        const SizedBox(height: 8),
        LoadingShimmer.rectangle(width: 120, height: 16),
        const SizedBox(height: 4),
        LoadingShimmer.rectangle(width: 80, height: 12),
      ],
    );
  }
}
