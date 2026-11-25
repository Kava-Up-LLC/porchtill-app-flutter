import 'core/appambit/analytics.dart';
import 'core/appambit/cloud_service.dart';
import 'core/appambit/diagnostics.dart';
import 'core/local_store.dart';
import 'features/items/data/items_repository.dart';
import 'features/owners/data/owners_repository.dart';
import 'features/start/data/sale_repository.dart';
import 'features/start/sale_session.dart';
import 'features/summary/data/summary_repository.dart';

/// Everything the screens need, built once in main.dart (and with fakes in tests).
class AppServices {
  AppServices({required this.cloud, required this.analytics, required this.diagnostics, required this.store})
    : sales = SaleRepository(cloud: cloud, store: store),
      owners = OwnersRepository(cloud: cloud, store: store),
      items = ItemsRepository(cloud: cloud, store: store),
      summary = SummaryRepository(cloud: cloud, store: store) {
    session = SaleSession(store: store, sales: sales);
  }

  final CloudService cloud;
  final Analytics analytics;
  final Diagnostics diagnostics;
  final LocalStore store;

  final SaleRepository sales;
  final OwnersRepository owners;
  final ItemsRepository items;
  final SummaryRepository summary;
  late final SaleSession session;
}
