import 'package:flutter/material.dart';

import '../../../app_services.dart';
import '../../../core/appambit/analytics.dart';
import '../../../core/money.dart';
import '../../../core/poller.dart';
import '../../../core/sale_code.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/alert_banner.dart';
import '../../../core/widgets/floating_tab_bar.dart';
import '../../../core/widgets/sticker.dart';
import '../../../core/widgets/total_card.dart';
import '../data/summary_repository.dart';
import '../summary_controller.dart';

/// End of day (design/screens/13): the total, one row per owner, and the line that proves it adds up.
class SummaryView extends StatefulWidget {
  const SummaryView({super.key, required this.services});

  final AppServices services;

  @override
  State<SummaryView> createState() => _SummaryViewState();
}

class _SummaryViewState extends State<SummaryView> {
  late final _c = SummaryController(repository: widget.services.summary, session: widget.services.session);
  late final _poller = Poller(
    onTick: _c.refresh,
    isVisible: () => mounted && (ModalRoute.of(context)?.isCurrent ?? true),
  );

  @override
  void initState() {
    super.initState();
    widget.services.analytics.track(Events.summaryViewed);
    _c.load();
    _poller.start();
  }

  @override
  void dispose() {
    _poller.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.services.session;
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: _c,
        builder: (context, _) {
          final s = _c.summary;
          final failure = _c.failure;
          final showSkeleton = _c.loading || s == null || (failure?.isNoConnection ?? false);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, FloatingTabBar.bottomSpace + 24),
            children: [
              Text(
                [
                  if (session.name.isNotEmpty) session.name,
                  if (session.code.isNotEmpty) SaleCode.format(session.code),
                ].join(' • '),
                style: AppText.label.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 4),
              const Text('End of day', style: AppText.display),
              const SizedBox(height: 18),
              if (failure != null) ...[AlertBanner(failure: failure, onRetry: _c.load), const SizedBox(height: 12)],
              if (showSkeleton)
                const SkeletonList(rows: 3)
              else ...[
                _TotalMade(summary: s),
                const SizedBox(height: 12),
                if (s.owners.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'No owners yet. Add them from New item.',
                      style: AppText.bodyRegular,
                      textAlign: TextAlign.center,
                    ),
                  )
                else ...[
                  _OwnersCard(summary: s),
                  const SizedBox(height: 12),
                  _CheckLine(summary: s),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TotalMade extends StatelessWidget {
  const _TotalMade({required this.summary});

  final SaleSummary summary;

  @override
  Widget build(BuildContext context) {
    final right = AppText.bodyRegular.copyWith(color: AppColors.navyText, fontSize: 15, height: 1.25);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(24)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total made', style: AppText.bodyRegular.copyWith(color: AppColors.navyText, fontSize: 15)),
                CountingMoney(cents: summary.totalCents, style: AppText.money.copyWith(fontSize: 40)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${summary.sold} sold', style: right),
                Text('${summary.left} left', style: right),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OwnersCard extends StatelessWidget {
  const _OwnersCard({required this.summary});

  final SaleSummary summary;

  @override
  Widget build(BuildContext context) {
    final rows = summary.owners;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.shadow,
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1, color: AppColors.line),
            _OwnerRow(owner: rows[i], totalCents: summary.totalCents),
          ],
        ],
      ),
    );
  }
}

class _OwnerRow extends StatelessWidget {
  const _OwnerRow({required this.owner, required this.totalCents});

  final OwnerTotal owner;
  final int totalCents;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.fromHex(owner.colorHex);
    final share = totalCents == 0 ? 0.0 : owner.cents / totalCents;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Avatar(name: owner.name, color: color, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(owner.name, style: AppText.body.copyWith(fontSize: 17, fontWeight: FontWeight.w700)),
                          Text(
                            '${owner.items} ${owner.items == 1 ? 'item' : 'items'} sold',
                            style: AppText.small.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    Text(Money.format(owner.cents), style: AppText.title.copyWith(fontSize: 24)),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    width: double.infinity,
                    height: 6,
                    child: Stack(
                      children: [
                        const Positioned.fill(child: ColoredBox(color: AppColors.bg)),
                        FractionallySizedBox(
                          widthFactor: share.clamp(0, 1),
                          child: ColoredBox(color: color, child: const SizedBox.expand()),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "$185 + $60 + $32 = $277": the proof that the owners add up to the total.
class _CheckLine extends StatelessWidget {
  const _CheckLine({required this.summary});

  final SaleSummary summary;

  @override
  Widget build(BuildContext context) {
    final ok = summary.addsUp;
    final parts = summary.owners.map((o) => Money.format(o.cents)).join(' + ');
    final text = '$parts ${ok ? '=' : '≠'} ${Money.format(summary.totalCents)}';
    final fg = ok ? AppColors.ok : AppColors.orangeText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: ok ? AppColors.okTint : AppColors.orangeTint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(ok ? Icons.check_rounded : Icons.warning_amber_rounded, size: 20, color: fg),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              text,
              style: AppText.body.copyWith(color: fg, fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
