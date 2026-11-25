import 'package:porchtill_app/app_services.dart';
import 'package:porchtill_app/core/appambit/analytics.dart';
import 'package:porchtill_app/core/appambit/cloud_service.dart';
import 'package:porchtill_app/core/appambit/diagnostics.dart';
import 'package:porchtill_app/core/errors.dart';
import 'package:porchtill_app/core/local_store.dart';

/// A tiny stand-in for the six Cloud Code functions, with the same answers, in memory.
class FakeCloud implements CloudService {
  bool offline = false;
  final calls = <String>[];
  final owners = <Map<String, dynamic>>[
    {'id': 'o-mom', 'name': 'Mom', 'color': '#F28AB2'},
    {'id': 'o-dad', 'name': 'Dad', 'color': '#6AA5F2'},
    {'id': 'o-leo', 'name': 'Leo', 'color': '#F6C445'},
  ];
  final items = <Map<String, dynamic>>[];

  /// Item ids someone else "sold" on another phone, by name.
  final soldElsewhere = <String, String>{};

  Map<String, dynamic> _owner(String id) => owners.firstWhere((o) => o['id'] == id);

  void addItem(String title, int cents, String ownerId, {String? soldBy}) {
    items.add({
      'id': 'i-${items.length + 1}',
      'number': items.length + 1,
      'title': title,
      'price_cents': cents,
      'owner': _owner(ownerId),
      'status': soldBy == null ? 'available' : 'sold',
      'sold_by_name': soldBy,
      'sold_at': soldBy == null ? null : '2026-11-28T16:42:00.000Z',
      'sold_by_me': false,
    });
  }

  int get _total => items.where((i) => i['status'] == 'sold').fold(0, (s, i) => s + (i['price_cents'] as int));

  @override
  Future<Map<String, dynamic>> call(String function, Map<String, dynamic> body) async {
    calls.add('$function:${body['action'] ?? ''}');
    if (offline) throw const AppFailure(FailureKind.noConnection);
    switch (function) {
      case 'sale':
        switch (body['action']) {
          case 'create':
            return {'ok': true, 'sale_id': 'sale-0001', 'code': 'R7K2Q9'};
          case 'peek':
            if (body['code'] != 'R7K2Q9') throw const AppFailure(FailureKind.notFound);
            return {'ok': true, 'name': 'Saturday sale', 'started_by': 'Mom', 'members': 3, 'items': 96};
          case 'join':
            return {'ok': true, 'sale_id': 'sale-0001'};
          case 'get':
            final sold = items.where((i) => i['status'] == 'sold').length;
            return {
              'ok': true,
              'sale': {'id': 'sale-0001', 'name': 'Saturday sale', 'code': 'R7K2Q9'},
              'members': [
                {'name': 'Mom'},
                {'name': 'Dad'},
                {'name': 'Leo'},
              ],
              'owners': owners,
              'total_cents': _total,
              'sold': sold,
              'count': items.length,
            };
        }
      case 'owners':
        if (owners.any((o) => (o['name'] as String).toLowerCase() == (body['name'] as String).toLowerCase())) {
          throw const AppFailure(FailureKind.duplicate);
        }
        owners.add({'id': 'o-${owners.length + 1}', 'name': body['name'], 'color': body['color']});
        return {'ok': true, 'owners': owners};
      case 'items':
        switch (body['action']) {
          case 'next_number':
            return {'ok': true, 'number': items.length + 1};
          case 'add':
            addItem(body['title'] as String, body['price_cents'] as int, body['owner_id'] as String);
            return {'ok': true, 'item': items.last};
          case 'list':
            final q = (body['q'] as String?)?.toLowerCase();
            var list = items.where(
              (i) => switch (body['filter']) {
                'available' => i['status'] == 'available',
                'sold' => i['status'] == 'sold',
                _ => true,
              },
            );
            if (q != null) {
              final n = int.tryParse(q.replaceAll('#', ''));
              list = list.where((i) => n != null ? i['number'] == n : (i['title'] as String).toLowerCase().contains(q));
            }
            final sold = items.where((i) => i['status'] == 'sold').length;
            return {
              'ok': true,
              'items': list.toList(),
              'counts': {'all': items.length, 'available': items.length - sold, 'sold': sold},
              'total_cents': _total,
            };
        }
      case 'sell':
        final item = items.firstWhere((i) => i['id'] == body['item_id']);
        final other = soldElsewhere[item['id']];
        if (other != null && item['status'] == 'available') {
          item.addAll({'status': 'sold', 'sold_by_name': other, 'sold_at': '2026-11-28T16:42:00.000Z'});
        }
        if (item['status'] == 'sold') {
          return {
            'ok': false,
            'error': 'ALREADY_SOLD',
            'sold_by_name': item['sold_by_name'],
            'seconds_ago': 8,
            'item': item,
            'total_cents': _total,
          };
        }
        item.addAll({
          'status': 'sold',
          'sold_by_name': 'Leo',
          'sold_by_me': true,
          'sold_at': DateTime.now().toUtc().toIso8601String(),
        });
        return {'ok': true, 'item': item, 'total_cents': _total};
      case 'undo':
        final item = items.firstWhere((i) => i['id'] == body['item_id']);
        item.addAll({'status': 'available', 'sold_by_name': null, 'sold_at': null, 'sold_by_me': false});
        return {'ok': true, 'item': item, 'total_cents': _total};
      case 'summary':
        final rows = [
          for (final o in owners)
            {
              'name': o['name'],
              'color': o['color'],
              'cents': items
                  .where((i) => i['status'] == 'sold' && (i['owner'] as Map)['id'] == o['id'])
                  .fold<int>(0, (s, i) => s + (i['price_cents'] as int)),
              'items': items.where((i) => i['status'] == 'sold' && (i['owner'] as Map)['id'] == o['id']).length,
            },
        ]..sort((a, b) => (b['cents'] as int).compareTo(a['cents'] as int));
        final sold = items.where((i) => i['status'] == 'sold').length;
        return {
          'ok': true,
          'total_cents': _total,
          'sold': sold,
          'left': items.length - sold,
          'owners': rows,
          'sum_check_cents': rows.fold<int>(0, (s, r) => s + (r['cents'] as int)),
        };
    }
    throw AppFailure(FailureKind.unexpected, function);
  }
}

class FakeDiagnostics implements Diagnostics {
  int crashes = 0;
  @override
  void testCrash() => crashes++;
}

AppServices fakeServices(FakeCloud cloud, {bool inSale = true}) => AppServices(
  cloud: cloud,
  analytics: NoAnalytics(),
  diagnostics: FakeDiagnostics(),
  store: inSale
      ? MemoryStore(saleId: 'sale-0001', myName: 'Leo', saleName: 'Saturday sale', saleCode: 'R7K2Q9')
      : MemoryStore(),
);
