import 'dart:async';

import '../../core/appambit/analytics.dart';
import '../../core/errors.dart';
import '../../core/loadable.dart';
import '../start/sale_session.dart';
import 'data/item.dart';
import 'data/items_repository.dart';

/// The Items tab: the live total, search, filters, Sold and Undo (F4, F5, F6).
class ItemsController extends LoadableController {
  ItemsController({required this.repository, required this.session, required this.analytics});

  final ItemsRepository repository;
  final SaleSession session;
  final Analytics analytics;

  List<Item> items = const [];
  ItemCounts counts = const ItemCounts();
  int totalCents = 0;
  ItemFilter filter = ItemFilter.all;
  String query = '';

  /// Items with a Sold or Undo on its way: their button shows a spinner and can't be tapped twice.
  final Set<String> pending = {};

  /// The row the Already sold sheet is about (2 px orange outline).
  String? highlightId;

  bool get searching => query.trim().isNotEmpty;
  bool get isEmptySale => loaded && counts.all == 0 && !searching;

  Timer? _debounce;
  int _reads = 0;

  @override
  Future<void> fetch() async {
    // The header (name, members, owners) changes rarely: read it on the first load, then every 30 s.
    if (_reads++ % 6 == 0) await session.refresh();
    final id = session.saleId;
    if (id == null) return;
    final page = await repository.list(id, query: query, filter: searching ? ItemFilter.all : filter);
    items = page.items;
    counts = page.counts;
    totalCents = page.totalCents;
  }

  void setFilter(ItemFilter f) {
    if (f == filter) return;
    filter = f;
    notify();
    unawaited(refresh());
  }

  /// Search by sticker number or part of the name, 300 ms after the last key.
  void search(String text) {
    query = text;
    notify();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => unawaited(refresh()));
  }

  /// Taps Sold. Answers what happened, or null when it didn't get through (the banner says why).
  Future<SellResult?> sell(Item item) async {
    final id = session.saleId;
    if (id == null || pending.contains(item.id)) return null;
    pending.add(item.id);
    notify();
    try {
      final r = await repository.sell(id, item.id);
      _replace(r.item, wasSold: item.isSold);
      totalCents = r.totalCents;
      switch (r) {
        case SoldNow():
          analytics.track(Events.itemSold);
        case AlreadySold():
          highlightId = item.id;
          analytics.track(Events.itemAlreadySold);
      }
      return r;
    } on AppFailure catch (e) {
      fail(e);
      return null;
    } finally {
      pending.remove(item.id);
      notify();
    }
  }

  /// Undo a sale, from the snackbar or the sold item sheet. True when it went through.
  Future<bool> undo(Item item, {required String from}) async {
    final id = session.saleId;
    if (id == null || pending.contains(item.id)) return false;
    pending.add(item.id);
    notify();
    try {
      final r = await repository.undo(id, item.id);
      final current = items.where((i) => i.id == item.id).firstOrNull;
      _replace(r.item, wasSold: current?.isSold ?? true);
      totalCents = r.totalCents;
      analytics.track(Events.saleUndone, {'from': from});
      return true;
    } on AppFailure catch (e) {
      fail(e);
      return false;
    } finally {
      pending.remove(item.id);
      notify();
    }
  }

  void clearHighlight() {
    if (highlightId == null) return;
    highlightId = null;
    notify();
  }

  /// Puts the cloud's answer for one item in the list and moves the counts with it. The row stays
  /// where it is until the next refresh, so "You · now" is visible right where it was tapped.
  void _replace(Item updated, {required bool wasSold}) {
    items = [for (final i in items) i.id == updated.id ? updated : i];
    if (updated.isSold != wasSold) counts = counts.afterSale(updated.isSold ? 1 : -1);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
