import '../../../core/appambit/cloud_service.dart';
import '../../../core/local_store.dart';
import 'item.dart';

class ItemCounts {
  const ItemCounts({this.all = 0, this.available = 0, this.sold = 0});

  final int all;
  final int available;
  final int sold;

  ItemCounts afterSale(int delta) => ItemCounts(all: all, available: available - delta, sold: sold + delta);
}

class ItemsPage {
  const ItemsPage({required this.items, required this.counts, required this.totalCents});

  final List<Item> items;
  final ItemCounts counts;
  final int totalCents;
}

/// What came back from tapping Sold.
sealed class SellResult {
  const SellResult(this.item, this.totalCents);
  final Item item;
  final int totalCents;
}

class SoldNow extends SellResult {
  const SoldNow(super.item, super.totalCents);
}

/// Someone else was first: "Already sold by Leo · 8 seconds ago".
class AlreadySold extends SellResult {
  const AlreadySold(super.item, super.totalCents, {required this.soldByName, required this.secondsAgo});
  final String soldByName;
  final int secondsAgo;
}

/// The `items`, `sell` and `undo` Cloud Code functions.
class ItemsRepository {
  ItemsRepository({required this.cloud, required this.store});

  final CloudService cloud;
  final LocalStore store;

  Map<String, dynamic> _base(String saleId) => {'device_id': store.deviceId, 'sale_id': saleId};

  Future<ItemsPage> list(String saleId, {String query = '', ItemFilter filter = ItemFilter.all}) async {
    final r = await cloud.call('items', {
      ..._base(saleId),
      'action': 'list',
      'filter': filter.name,
      if (query.trim().isNotEmpty) 'q': query.trim(),
    });
    final c = Map<String, dynamic>.from(r['counts'] as Map);
    return ItemsPage(
      items: [for (final i in r['items'] as List) Item.fromJson(Map<String, dynamic>.from(i as Map))],
      counts: ItemCounts(
        all: (c['all'] as num).toInt(),
        available: (c['available'] as num).toInt(),
        sold: (c['sold'] as num).toInt(),
      ),
      totalCents: (r['total_cents'] as num).toInt(),
    );
  }

  Future<int> nextNumber(String saleId) async {
    final r = await cloud.call('items', {..._base(saleId), 'action': 'next_number'});
    return (r['number'] as num).toInt();
  }

  Future<Item> add(String saleId, {required String title, required int priceCents, required String ownerId}) async {
    final r = await cloud.call('items', {
      ..._base(saleId),
      'action': 'add',
      'title': title,
      'price_cents': priceCents,
      'owner_id': ownerId,
    });
    return Item.fromJson(Map<String, dynamic>.from(r['item'] as Map));
  }

  Future<SellResult> sell(String saleId, String itemId) async {
    final r = await cloud.call('sell', {..._base(saleId), 'item_id': itemId});
    final item = Item.fromJson(Map<String, dynamic>.from(r['item'] as Map));
    final total = (r['total_cents'] as num).toInt();
    if (r['ok'] == true) return SoldNow(item, total);
    return AlreadySold(
      item,
      total,
      soldByName: (r['sold_by_name'] as String?) ?? 'someone',
      secondsAgo: (r['seconds_ago'] as num?)?.toInt() ?? 0,
    );
  }

  Future<({Item item, int totalCents})> undo(String saleId, String itemId) async {
    final r = await cloud.call('undo', {..._base(saleId), 'item_id': itemId});
    return (
      item: Item.fromJson(Map<String, dynamic>.from(r['item'] as Map)),
      totalCents: (r['total_cents'] as num).toInt(),
    );
  }
}
