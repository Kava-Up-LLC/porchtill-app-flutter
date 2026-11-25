import '../../../core/appambit/cloud_service.dart';
import '../../../core/local_store.dart';

class OwnerTotal {
  const OwnerTotal({required this.name, required this.colorHex, required this.cents, required this.items});

  final String name;
  final String colorHex;
  final int cents;
  final int items;
}

class SaleSummary {
  const SaleSummary({
    required this.totalCents,
    required this.sold,
    required this.left,
    required this.owners,
    required this.sumCheckCents,
  });

  final int totalCents;
  final int sold;
  final int left;
  final List<OwnerTotal> owners;
  final int sumCheckCents;

  bool get addsUp => sumCheckCents == totalCents;
}

class SummaryRepository {
  SummaryRepository({required this.cloud, required this.store});

  final CloudService cloud;
  final LocalStore store;

  Future<SaleSummary> summary(String saleId) async {
    final r = await cloud.call('summary', {'device_id': store.deviceId, 'sale_id': saleId});
    return SaleSummary(
      totalCents: (r['total_cents'] as num).toInt(),
      sold: (r['sold'] as num).toInt(),
      left: (r['left'] as num).toInt(),
      sumCheckCents: (r['sum_check_cents'] as num).toInt(),
      owners: [
        for (final o in r['owners'] as List)
          OwnerTotal(
            name: (o as Map)['name'] as String,
            colorHex: o['color'] as String,
            cents: (o['cents'] as num).toInt(),
            items: (o['items'] as num).toInt(),
          ),
      ],
    );
  }
}
