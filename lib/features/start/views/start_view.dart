import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app.dart';
import '../../../app_services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/sticker.dart';
import 'join_view.dart';
import 'sale_created_view.dart';
import 'start_sale_sheet.dart';

/// Start (design/screens/01): the sticker collage, **Start a sale** and **Join with a code**.
class StartView extends StatelessWidget {
  const StartView({super.key, required this.services});

  final AppServices services;

  Future<void> _start(BuildContext context) async {
    final created = await showStartSaleSheet(context, services);
    if (created != true || !context.mounted) return;
    final nav = Navigator.of(context);
    nav.pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => HomeShell(services: services)), (_) => false);
    nav.push(MaterialPageRoute<void>(builder: (_) => SaleCreatedView(services: services)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Align(alignment: Alignment(0, -0.4), child: _Collage()),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Run your garage sale together', style: AppText.display),
                    const SizedBox(height: 12),
                    Text(
                      'Everyone sells from their own phone. One total, nothing sold twice, and you know whose money is whose.',
                      style: AppText.bodyRegular.copyWith(fontSize: 17),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              PrimaryButton(label: 'Start a sale', onPressed: () => _start(context)),
              const SizedBox(height: 12),
              OutlineButtonWide(
                label: 'Join with a code',
                onPressed: () =>
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => JoinView(services: services))),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _Collage extends StatelessWidget {
  const _Collage();

  @override
  Widget build(BuildContext context) {
    Widget sticker(double left, double top, double size, Color color, String label, double degrees) => Positioned(
      left: left,
      top: top,
      child: Transform.rotate(
        angle: degrees * math.pi / 180,
        child: Sticker(color: color, label: label, size: size, shadow: true),
      ),
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 290,
        height: 280,
        child: Stack(
          children: [
            sticker(0, 20, 150, AppColors.stickers[0], r'$15', -5),
            sticker(150, 0, 110, AppColors.stickers[2], '#12', 6),
            sticker(160, 130, 120, AppColors.stickers[1], r'$5', 0),
            sticker(20, 180, 90, AppColors.stickers[3], r'$40', 10),
          ],
        ),
      ),
    );
  }
}
