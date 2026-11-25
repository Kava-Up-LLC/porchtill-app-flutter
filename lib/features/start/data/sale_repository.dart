import '../../../core/appambit/cloud_service.dart';
import '../../../core/local_store.dart';
import '../../owners/data/owner.dart';

/// The sale card on Join: "Saturday sale · Started by Mom · 3 people · 96 items".
class SalePeek {
  const SalePeek({required this.name, required this.startedBy, required this.members, required this.items});

  final String name;
  final String? startedBy;
  final int members;
  final int items;
}

/// Everything the header needs: name, code, the phones in it and the owners.
class SaleInfo {
  const SaleInfo({
    required this.id,
    required this.name,
    required this.code,
    required this.members,
    required this.owners,
    required this.totalCents,
    required this.sold,
    required this.count,
  });

  final String id;
  final String name;
  final String code;
  final List<String> members;
  final List<Owner> owners;
  final int totalCents;
  final int sold;
  final int count;
}

/// The `sale` Cloud Code function: create, peek, join, get.
class SaleRepository {
  SaleRepository({required this.cloud, required this.store});

  final CloudService cloud;
  final LocalStore store;

  Future<({String saleId, String code})> create({required String myName, required String saleName}) async {
    final r = await cloud.call('sale', {
      'device_id': store.deviceId,
      'action': 'create',
      'my_name': myName,
      'name': saleName,
      'owners': const <Object>[],
    });
    return (saleId: r['sale_id'] as String, code: r['code'] as String);
  }

  Future<SalePeek> peek(String code) async {
    final r = await cloud.call('sale', {'device_id': store.deviceId, 'action': 'peek', 'code': code});
    return SalePeek(
      name: r['name'] as String,
      startedBy: r['started_by'] as String?,
      members: (r['members'] as num).toInt(),
      items: (r['items'] as num).toInt(),
    );
  }

  Future<String> join({required String code, required String myName}) async {
    final r = await cloud.call('sale', {
      'device_id': store.deviceId,
      'action': 'join',
      'code': code,
      'my_name': myName,
    });
    return r['sale_id'] as String;
  }

  Future<SaleInfo> get(String saleId) async {
    final r = await cloud.call('sale', {'device_id': store.deviceId, 'action': 'get', 'sale_id': saleId});
    final sale = Map<String, dynamic>.from(r['sale'] as Map);
    return SaleInfo(
      id: sale['id'] as String,
      name: sale['name'] as String,
      code: sale['code'] as String,
      members: [for (final m in r['members'] as List) (m as Map)['name'] as String],
      owners: [for (final o in r['owners'] as List) Owner.fromJson(Map<String, dynamic>.from(o as Map))],
      totalCents: (r['total_cents'] as num).toInt(),
      sold: (r['sold'] as num).toInt(),
      count: (r['count'] as num).toInt(),
    );
  }
}
