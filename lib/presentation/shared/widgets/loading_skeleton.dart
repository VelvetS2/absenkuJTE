import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';

class LoadingSkeleton extends StatelessWidget {
  final Widget child;

  const LoadingSkeleton({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: child,
    );
  }
}

class SkeletonCard extends StatelessWidget {
  final double height;
  final double width;

  const SkeletonCard({super.key, this.height = 100, this.width = double.infinity});

  @override
  Widget build(BuildContext context) {
    return LoadingSkeleton(
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppRadius.cardRadius,
        ),
      ),
    );
  }
}

class SkeletonText extends StatelessWidget {
  final double width;
  final double height;

  const SkeletonText({super.key, this.width = 100, this.height = 16});

  @override
  Widget build(BuildContext context) {
    return LoadingSkeleton(
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
