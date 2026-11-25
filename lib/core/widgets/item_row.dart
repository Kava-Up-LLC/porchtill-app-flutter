import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'sticker.dart';

/// One item (DESIGN.md §5): sticker 48 · title · "Mom’s · $15" · **Sold** button or the sold chip.
/// Sold rows fade their text to 75%.
class ItemRow extends StatelessWidget {
  const ItemRow({
    super.key,
    required this.color,
    required this.number,
    required this.title,
    required this.ownerName,
    required this.price,
    required this.soldLabel,
    required this.onSold,
    this.onTap,
    this.busy = false,
    this.highlight = false,
  });

  final Color color;
  final int number;
  final String title;
  final String ownerName;
  final String price;

  /// "Leo · 10:42" when sold, null when available.
  final String? soldLabel;
  final VoidCallback onSold;
  final VoidCallback? onTap;
  final bool busy;

  /// A 2 px orange outline: the row the Already sold sheet is about.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final sold = soldLabel != null;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: highlight ? const BorderSide(color: AppColors.orange, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              Sticker(color: color, label: '#$number', size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Opacity(
                  opacity: sold ? 0.75 : 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.body, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '$ownerName’s · '),
                            TextSpan(
                              text: price,
                              style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        style: AppText.small,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: sold
                    ? SoldChip(key: const ValueKey('chip'), label: soldLabel!)
                    : _SoldButton(onPressed: onSold, busy: busy),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoldButton extends StatelessWidget {
  const _SoldButton({required this.onPressed, required this.busy});

  final VoidCallback onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      width: 68,
      child: OutlinedButton(
        onPressed: busy ? null : onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: const BorderSide(color: AppColors.orange, width: 2),
          foregroundColor: AppColors.orangeText,
          shape: const StadiumBorder(),
          minimumSize: const Size(68, 44),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        child: busy
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.orange),
              )
            : Text('Sold', style: AppText.body.copyWith(color: AppColors.orangeText)),
      ),
    );
  }
}

/// `okTint` chip with a check: "Leo · 10:42", "You · now", "Counted once in the total".
class SoldChip extends StatelessWidget {
  const SoldChip({super.key, required this.label, this.height = 30});

  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const ShapeDecoration(color: AppColors.okTint, shape: StadiumBorder()),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_rounded, size: 16, color: AppColors.ok),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppText.small.copyWith(color: AppColors.ok, fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
