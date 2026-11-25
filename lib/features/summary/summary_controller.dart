import '../../core/loadable.dart';
import '../start/sale_session.dart';
import 'data/summary_repository.dart';

/// End of day (F6): the total and how much each owner gets.
class SummaryController extends LoadableController {
  SummaryController({required this.repository, required this.session});

  final SummaryRepository repository;
  final SaleSession session;

  SaleSummary? summary;

  @override
  Future<void> fetch() async {
    final id = session.saleId;
    if (id == null) return;
    summary = await repository.summary(id);
  }
}
