import 'package:flutter/material.dart';

import '../money.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// The navy card that answers "how much have we made?" (DESIGN.md §5). The money counts up to a
/// new amount in 300 ms (DESIGN.md §7).
class TotalCard extends StatelessWidget {
  const TotalCard({super.key, required this.totalCents, required this.sold, required this.count, required this.phones});

  final int totalCents;
  final int sold;
  final int count;
  final int phones;

  @override
  Widget build(BuildContext context) {
    final progress = count == 0 ? 0.0 : sold / count;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Made so far', style: AppText.label.copyWith(color: AppColors.navyText, fontSize: 14)),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: LiveDot(phones: phones),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          CountingMoney(cents: totalCents, style: AppText.money),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              width: double.infinity,
              height: 8,
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: AppColors.surface.withValues(alpha: 0.14))),
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: progress),
                    duration: const Duration(milliseconds: 300),
                    builder: (context, v, _) => FractionallySizedBox(
                      widthFactor: v.clamp(0, 1),
                      child: const ColoredBox(color: AppColors.yellow, child: SizedBox.expand()),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            count == 0 ? 'No items yet' : '$sold of $count items sold',
            style: AppText.bodyRegular.copyWith(color: AppColors.navyText, fontSize: 14, height: 1.2),
          ),
        ],
      ),
    );
  }
}

/// "● Live on 3 phones".
class LiveDot extends StatelessWidget {
  const LiveDot({super.key, required this.phones});

  final int phones;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(color: AppColors.live, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'Live on $phones ${phones == 1 ? 'phone' : 'phones'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodyRegular.copyWith(color: AppColors.navyText, fontSize: 13, height: 1.2),
          ),
        ),
      ],
    );
  }
}

/// A money amount that counts up (or down) to [cents] in 300 ms.
class CountingMoney extends StatelessWidget {
  const CountingMoney({super.key, required this.cents, required this.style});

  final int cents;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: cents.toDouble()),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, v, _) => Text(Money.format(v == cents ? cents : v.round()), style: style),
    );
  }
}
