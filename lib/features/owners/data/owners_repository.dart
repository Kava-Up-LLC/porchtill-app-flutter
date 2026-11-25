import '../../../core/appambit/cloud_service.dart';
import '../../../core/local_store.dart';
import 'owner.dart';

class OwnersRepository {
  OwnersRepository({required this.cloud, required this.store});

  final CloudService cloud;
  final LocalStore store;

  /// Adds an owner and answers with every owner of the sale. Throws `duplicate` for a name that
  /// is already there.
  Future<List<Owner>> add({required String saleId, required String name, required String colorHex}) async {
    final r = await cloud.call('owners', {
      'device_id': store.deviceId,
      'sale_id': saleId,
      'action': 'add',
      'name': name,
      'color': colorHex,
    });
    return [for (final o in r['owners'] as List) Owner.fromJson(Map<String, dynamic>.from(o as Map))];
  }
}
