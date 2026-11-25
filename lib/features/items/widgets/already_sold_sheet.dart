import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/item_row.dart';
import '../../../core/widgets/sticker.dart';
import '../data/item.dart';
import '../data/items_repository.dart';

/// The key moment (design/screens/10): someone else sold it first.
Future<void> showAlreadySoldSheet(BuildContext context, AlreadySold r) =>
    showAppSheet<void>(context, (_) => AlreadySoldSheet(result: r));

class AlreadySoldSheet extends StatelessWidget {
  const AlreadySoldSheet({super.key, required this.result});

  final AlreadySold result;

  @override
  Widget build(BuildContext context) {
    final item = result.item;
    return Column(
      children: [
        SizedBox(
          width: 110,
          height: 104,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                child: Sticker(color: item.owner.color, label: '#${item.number}', size: 96),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 3),
                  ),
                  child: const Icon(Icons.warning_amber_rounded, size: 22, color: AppColors.surface),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Already sold by ${result.soldByName}',
          textAlign: TextAlign.center,
          style: AppText.title.copyWith(fontSize: 26),
        ),
        const SizedBox(height: 8),
        Text(
          '${item.title} · ${Money.format(item.priceCents)} · ${agoText(result.secondsAgo)}',
          textAlign: TextAlign.center,
          style: AppText.bodyRegular.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 18),
        const SoldChip(label: 'Counted once in the total', height: 34),
        const SizedBox(height: 24),
        PrimaryButton(label: 'Got it', color: AppColors.ink, onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}
