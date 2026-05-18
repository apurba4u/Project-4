// shimmer_loading.dart
// Premium loading shimmer state builder. List/Cards render hobar purbe dynamic skeleton loader hishebe eta use kora hoy.

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';

class ShimmerLoader extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const ShimmerLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = AppRadius.baseBorder,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isDark ? const Color(0xFF242F4D) : const Color(0xFFE2E8F0);
    final highlightColor = isDark ? const Color(0xFF2C395B) : const Color(0xFFF1F5F9);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius,
        ),
      ),
    );
  }

  // --- Prebuilt Skeleton templates for quick layout mocking ---

  static Widget cardList({int count = 3}) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, __) => const Row(
        children: [
          ShimmerLoader(width: 48, height: 48, borderRadius: AppRadius.mdBorder),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerLoader(width: 140, height: 16),
                SizedBox(height: 6),
                ShimmerLoader(width: 80, height: 12),
              ],
            ),
          ),
          ShimmerLoader(width: 60, height: 16),
        ],
      ),
    );
  }

  static Widget bentoMetrics() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.gutter,
        mainAxisSpacing: AppSpacing.gutter,
        childAspectRatio: 1.4,
      ),
      itemCount: 4,
      itemBuilder: (_, __) => Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
          borderRadius: AppRadius.lgBorder,
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerLoader(width: 70, height: 12),
                ShimmerLoader(width: 24, height: 24, borderRadius: AppRadius.pillBorder),
              ],
            ),
            ShimmerLoader(width: 90, height: 20),
            ShimmerLoader(width: 110, height: 8),
          ],
        ),
      ),
    );
  }
}
