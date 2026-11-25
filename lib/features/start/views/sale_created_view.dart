import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app_services.dart';
import '../../../core/appambit/analytics.dart';
import '../../../core/sale_code.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/nav_bar.dart';
import '../../../core/widgets/navy_snackbar.dart';
import '../../../core/widgets/owner_chip.dart';
import '../../owners/add_owner_sheet.dart';

/// New sale (design/screens/03): the code to share, and who has things to sell.
/// It sits on top of Items: back and **Start adding items** both land there.
class SaleCreatedView extends StatelessWidget {
  const SaleCreatedView({super.key, required this.services});

  final AppServices services;

  void _done(BuildContext context) {
    services.analytics.track(Events.saleCreated, {'owners': '${services.session.owners.length}'});
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final session = services.session;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _done(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: session,
            builder: (context, _) => Column(
              children: [
                NavBar(title: 'New sale', onBack: () => _done(context)),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    children: [
                      _CodeCard(code: session.code, saleName: session.name),
                      const SizedBox(height: 28),
                      Text('Who has things to sell?', style: AppText.label.copyWith(fontSize: 16)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 12,
                        children: [
                          for (final o in session.owners) OwnerChip(name: o.name, color: o.color),
                          if (session.canAddOwner)
                            AddChip(label: 'Add owner', onTap: () => showAddOwnerSheet(context, services)),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          'Each owner gets a sticker color, so you can tell whose item it is at a glance.',
                          style: AppText.bodyRegular.copyWith(fontSize: 15, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: PrimaryButton(label: 'Start adding items', onPressed: () => _done(context)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.code, required this.saleName});

  final String code;
  final String saleName;

  @override
  Widget build(BuildContext context) {
    final pretty = SaleCode.format(code);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.shadow,
      ),
      child: Column(
        children: [
          Text('Share this code with your family', style: AppText.bodyRegular),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(pretty, style: AppText.code),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PillButton(
                label: 'Copy',
                icon: Icons.content_copy_rounded,
                background: AppColors.surface,
                foreground: AppColors.ink,
                outline: AppColors.line,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: pretty));
                  if (context.mounted) showNavySnackbar(context, bold: 'Code copied', aboveTabBar: false);
                },
              ),
              const SizedBox(width: 10),
              PillButton(
                label: 'Share',
                icon: Icons.ios_share_rounded,
                background: AppColors.ink,
                onPressed: () {
                  final box = context.findRenderObject() as RenderBox?;
                  SharePlus.instance.share(
                    ShareParams(
                      text: 'Join "$saleName" on Porchtill with the code $pretty',
                      sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
