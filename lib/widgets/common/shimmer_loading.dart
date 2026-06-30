import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../config/app_colors.dart';

/// Generic shimmer placeholder — wraps any widget with shimmer effect
class ShimmerLoading extends StatelessWidget {
  final Widget child;

  const ShimmerLoading({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.spaceMid,
      highlightColor: AppColors.spaceBright.withValues(alpha: 0.2),
      child: child,
    );
  }
}

/// Shimmer placeholder for a task card
class TaskCardShimmer extends StatelessWidget {
  const TaskCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _box(80, 18),
                const SizedBox(width: 8),
                _box(60, 18),
                const Spacer(),
                _box(70, 18),
              ],
            ),
            const SizedBox(height: 10),
            _box(double.infinity, 16),
            const SizedBox(height: 6),
            _box(200, 14),
            const SizedBox(height: 12),
            Row(children: [_box(100, 14), const Spacer(), _box(80, 14)]),
          ],
        ),
      ),
    );
  }

  Widget _box(double w, double h) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: AppColors.spaceDeep,
          borderRadius: BorderRadius.circular(6),
        ),
      );
}

/// Shimmer for stats cards row
class StatsRowShimmer extends StatelessWidget {
  final int count;

  const StatsRowShimmer({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Row(
        children: List.generate(count, (i) {
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(
                left: i == 0 ? 16 : 6,
                right: i == count - 1 ? 16 : 6,
              ),
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
            ),
          );
        }),
      ),
    );
  }
}
