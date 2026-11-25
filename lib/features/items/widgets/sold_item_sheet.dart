import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/alert_banner.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/sticker.dart';
import '../data/item.dart';
import '../items_controller.dart';

/// A sold item (design/screens/12): who sold it and when, and **Undo sale**.
Future<void> showSoldItemSheet(BuildContext context, ItemsController c, Item item) =>
    showAppSheet<void>(context, (_) => SoldItemSheet(controller: c, item: item));

class SoldItemSheet extends StatelessWidget {
  const SoldItemSheet({super.key, required this.controller, required this.item});

  final ItemsController controller;
  final Item item;

  Future<void> _undo(BuildContext context) async {
    if (await controller.undo(item, from: 'sheet') && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final price = Money.format(item.priceCents);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final busy = controller.pending.contains(item.id);
        final failure = controller.failure;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Sticker(color: item.owner.color, label: '#${item.number}', size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: AppText.title.copyWith(fontSize: 24),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${item.owner.name}’s · $price',
                        style: AppText.bodyRegular.copyWith(fontSize: 16, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(18)),
              child: Column(
                children: [
                  _InfoRow(label: 'Status', value: 'Sold', valueColor: AppColors.ok),
                  const Divider(height: 1, color: AppColors.line),
                  _InfoRow(label: 'Sold by', value: item.soldByMe ? 'You' : (item.soldByName ?? '—')),
                  const Divider(height: 1, color: AppColors.line),
                  _InfoRow(
                    label: 'When',
                    value: item.soldAt == null ? '—' : DateFormat('h:mm a').format(item.soldAt!).toLowerCase(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (failure != null) ...[
              AlertBanner(failure: failure, onRetry: () => _undo(context)),
              const SizedBox(height: 12),
            ],
            OutlineButtonWide(
              label: 'Undo sale',
              icon: Icons.undo_rounded,
              color: AppColors.orange,
              textColor: AppColors.orangeText,
              busy: busy,
              onPressed: () => _undo(context),
            ),
            const SizedBox(height: 12),
            Text(
              'It goes back to Available and $price comes off the total.',
              textAlign: TextAlign.center,
              style: AppText.bodyRegular.copyWith(fontSize: 15, height: 1.35),
            ),
          ],
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.valueColor = AppColors.ink});

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Text(label, style: AppText.bodyRegular.copyWith(fontSize: 16)),
          const Spacer(),
          Text(value, style: AppText.body.copyWith(color: valueColor)),
        ],
      ),
    );
  }
}
