import 'package:flutter/material.dart';

import '../errors.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'buttons.dart';

/// "No connection · Sales need internet so nothing is sold twice." with **Retry** (DESIGN.md §5).
/// The same banner on every screen; other failures use the same card with their own words.
class AlertBanner extends StatelessWidget {
  const AlertBanner({super.key, required this.failure, this.onRetry});

  final AppFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.shadow,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: AppColors.orangeTint, shape: BoxShape.circle),
            child: Icon(
              failure.isNoConnection ? Icons.wifi_off_rounded : Icons.warning_amber_rounded,
              size: 20,
              color: AppColors.orangeText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(failure.title, style: AppText.body),
                const SizedBox(height: 2),
                Text(failure.message, style: AppText.small.copyWith(fontSize: 13.5)),
              ],
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 8),
            PillButton(label: 'Retry', onPressed: onRetry, height: 38, fontSize: 15),
          ],
        ],
      ),
    );
  }
}

/// Grey blocks under the banner and while the first load runs.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.height = 64, this.radius = 18});

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(color: AppColors.skeleton, borderRadius: BorderRadius.circular(radius)),
    );
  }
}

/// The list skeleton of design/screens/14: one big card and four rows.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.card = true, this.rows = 4});

  final bool card;
  final int rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (card) ...[const Skeleton(height: 130, radius: 24), const SizedBox(height: 8)],
        for (var i = 0; i < rows; i++) ...[const Skeleton(), const SizedBox(height: 8)],
      ],
    );
  }
}
