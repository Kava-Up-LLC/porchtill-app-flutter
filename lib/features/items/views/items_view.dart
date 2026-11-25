import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app_services.dart';
import '../../../core/money.dart';
import '../../../core/poller.dart';
import '../../../core/sale_code.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/alert_banner.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/floating_tab_bar.dart';
import '../../../core/widgets/item_row.dart';
import '../../../core/widgets/navy_snackbar.dart';
import '../../../core/widgets/sale_header.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/sticker.dart';
import '../../../core/widgets/total_card.dart';
import '../data/item.dart';
import '../data/items_repository.dart';
import '../items_controller.dart';
import '../widgets/already_sold_sheet.dart';
import '../widgets/sold_item_sheet.dart';

/// Items (design/screens/05, 07–11, 14): header, live total, search, filters, rows with **Sold**.
class ItemsView extends StatefulWidget {
  const ItemsView({super.key, required this.services, required this.onAddItem});

  final AppServices services;
  final VoidCallback onAddItem;

  @override
  State<ItemsView> createState() => _ItemsViewState();
}

class _ItemsViewState extends State<ItemsView> {
  late final _c = ItemsController(
    repository: widget.services.items,
    session: widget.services.session,
    analytics: widget.services.analytics,
  );
  late final _poller = Poller(
    onTick: _c.refresh,
    isVisible: () => mounted && (ModalRoute.of(context)?.isCurrent ?? true),
  );
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _c.load();
    _poller.start();
  }

  @override
  void dispose() {
    _poller.dispose();
    _c.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _sell(Item item) async {
    final r = await _c.sell(item);
    if (!mounted || r == null) return;
    switch (r) {
      case SoldNow():
        HapticFeedback.lightImpact();
        showNavySnackbar(
          context,
          bold: '#${item.number} sold',
          rest: '${Money.format(item.priceCents)} added',
          onUndo: () => _c.undo(r.item, from: 'snackbar'),
        );
      case AlreadySold():
        HapticFeedback.mediumImpact();
        await showAlreadySoldSheet(context, r);
        _c.clearHighlight();
    }
  }

  void _copyCode() {
    final code = widget.services.session.code;
    Clipboard.setData(ClipboardData(text: SaleCode.format(code)));
    showNavySnackbar(context, bold: 'Code copied', rest: SaleCode.format(code));
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.services.session;
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: Listenable.merge([_c, session]),
        builder: (context, _) {
          final failure = _c.failure;
          final showSkeleton = _c.loading || (failure != null && (failure.isNoConnection || !_c.loaded));
          final now = DateTime.now();
          return ListView(
            padding: const EdgeInsets.only(bottom: FloatingTabBar.bottomSpace + 24),
            children: [
              SaleHeader(
                name: session.name.isEmpty ? 'Garage sale' : session.name,
                code: session.code,
                members: session.memberDots,
                onCopyCode: _copyCode,
                onLongPressName: widget.services.diagnostics.testCrash,
              ),
              const SizedBox(height: 16),
              if (failure != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: AlertBanner(failure: failure, onRetry: _c.load),
                ),
              if (showSkeleton)
                const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: SkeletonList())
              else ...[
                if (!_c.searching)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TotalCard(
                      totalCents: _c.totalCents,
                      sold: _c.counts.sold,
                      count: _c.counts.all,
                      phones: session.members.isEmpty ? 1 : session.members.length,
                    ),
                  ),
                if (_c.isEmptySale)
                  _EmptySale(onAddItem: widget.onAddItem)
                else ...[
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, _c.searching ? 0 : 14, 20, 12),
                    child: SearchField(controller: _search, onChanged: _c.search, results: _c.items.length),
                  ),
                  if (!_c.searching) ...[
                    FilterChipsRow<ItemFilter>(
                      selected: _c.filter,
                      onSelect: _c.setFilter,
                      options: [
                        (value: ItemFilter.all, label: 'All', count: _c.counts.all),
                        (value: ItemFilter.available, label: 'Available', count: _c.counts.available),
                        (value: ItemFilter.sold, label: 'Sold', count: _c.counts.sold),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  for (final item in _c.items)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: ItemRow(
                        key: ValueKey(item.id),
                        color: item.owner.color,
                        number: item.number,
                        title: item.title,
                        ownerName: item.owner.name,
                        price: Money.format(item.priceCents),
                        soldLabel: item.soldLabel(now),
                        busy: _c.pending.contains(item.id),
                        highlight: _c.highlightId == item.id,
                        onSold: () => _sell(item),
                        onTap: item.isSold ? () => showSoldItemSheet(context, _c, item) : null,
                      ),
                    ),
                  if (_c.searching || _c.items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 4, 28, 0),
                      child: Text(
                        _c.searching
                            ? '${_c.items.isEmpty ? 'Nothing matches. ' : ''}'
                                  'Type the number on the sticker, or part of the name.'
                            : switch (_c.filter) {
                                ItemFilter.sold => 'Nothing sold yet.',
                                ItemFilter.available => 'Everything is sold!',
                                ItemFilter.all => '',
                              },
                        textAlign: TextAlign.center,
                        style: AppText.bodyRegular.copyWith(fontSize: 14),
                      ),
                    ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

/// "Add your first item" (design/screens/05).
class _EmptySale extends StatelessWidget {
  const _EmptySale({required this.onAddItem});

  final VoidCallback onAddItem;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 0),
      child: Column(
        children: [
          SizedBox(
            width: 108,
            height: 90,
            child: Stack(
              children: [
                Positioned(left: 0, bottom: 0, child: Sticker(color: AppColors.stickers[0], size: 70)),
                Positioned(right: 0, top: 0, child: Sticker(color: AppColors.stickers[2], size: 60)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Add your first item', style: AppText.title.copyWith(fontSize: 24)),
          const SizedBox(height: 8),
          Text(
            'Each item gets a number. Write it on the sticker so anyone can find it fast.',
            textAlign: TextAlign.center,
            style: AppText.bodyRegular.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 20),
          PillButton(label: 'Add item', icon: Icons.add_rounded, onPressed: onAddItem, height: 50),
        ],
      ),
    );
  }
}
