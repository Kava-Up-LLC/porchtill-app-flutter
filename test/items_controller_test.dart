import 'package:flutter_test/flutter_test.dart';
import 'package:porchtill_app/core/appambit/analytics.dart';
import 'package:porchtill_app/core/errors.dart';
import 'package:porchtill_app/features/items/data/item.dart';
import 'package:porchtill_app/features/items/data/items_repository.dart';
import 'package:porchtill_app/features/items/items_controller.dart';

import 'fakes.dart';

void main() {
  late FakeCloud cloud;
  late ItemsController c;
  late NoAnalytics analytics;

  setUp(() async {
    cloud = FakeCloud()
      ..addItem('Brass table lamp', 1500, 'o-mom')
      ..addItem('Fishing rod', 2000, 'o-dad')
      ..addItem('Skateboard', 1800, 'o-leo', soldBy: 'Leo');
    final s = fakeServices(cloud);
    analytics = s.analytics as NoAnalytics;
    c = ItemsController(repository: s.items, session: s.session, analytics: analytics);
    await c.load();
  });

  test('loads items, counts and the total', () {
    expect(c.items.map((i) => i.number), [1, 2, 3]);
    expect(c.totalCents, 1800);
    expect((c.counts.all, c.counts.available, c.counts.sold), (3, 2, 1));
  });

  test('sell ok: the row shows "You · now", the total and the counts move', () async {
    final r = await c.sell(c.items.first);
    expect(r, isA<SoldNow>());
    expect(c.items.first.soldLabel(DateTime.now()), 'You · now');
    expect(c.totalCents, 3300);
    expect((c.counts.available, c.counts.sold), (1, 2));
    expect(analytics.events, contains(Events.itemSold));
  });

  test('already sold: says who, keeps the total right, highlights the row', () async {
    cloud.soldElsewhere['i-1'] = 'Leo';
    final r = await c.sell(c.items.first);
    expect(r, isA<AlreadySold>());
    expect((r! as AlreadySold).soldByName, 'Leo');
    expect(c.totalCents, 3300);
    expect(c.highlightId, 'i-1');
    expect(c.items.first.isSold, isTrue);
    expect(analytics.events, contains(Events.itemAlreadySold));
  });

  test('undo puts it back and takes the money off', () async {
    await c.sell(c.items.first);
    expect(await c.undo(c.items.first, from: 'snackbar'), isTrue);
    expect(c.items.first.isSold, isFalse);
    expect(c.totalCents, 1800);
    expect((c.counts.available, c.counts.sold), (2, 1));
    expect(analytics.events, contains(Events.saleUndone));
  });

  test('offline: Sold marks nothing and the banner says No connection', () async {
    cloud.offline = true;
    final r = await c.sell(c.items.first);
    expect(r, isNull);
    expect(c.items.first.isSold, isFalse);
    expect(c.failure?.kind, FailureKind.noConnection);
    expect(c.totalCents, 1800);
  });

  test('filter and search go to the cloud', () async {
    c.setFilter(ItemFilter.sold);
    await Future<void>.delayed(Duration.zero);
    await c.refresh();
    expect(c.items.map((i) => i.title), ['Skateboard']);
    c.search('2');
    await Future<void>.delayed(const Duration(milliseconds: 350));
    await c.refresh();
    expect(c.items.map((i) => i.number), [2]);
  });
}
