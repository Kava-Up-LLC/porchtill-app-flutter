import '../../core/appambit/analytics.dart';
import '../../core/errors.dart';
import '../../core/loadable.dart';
import '../owners/data/owner.dart';
import '../start/sale_session.dart';
import 'data/item.dart';
import 'data/items_repository.dart';
import 'item_draft.dart';

/// New item (F3): the next number, the form, and saving it. The number shown is a preview; the
/// cloud picks the real one inside the insert, so two phones never share one.
class NewItemController extends LoadableController {
  NewItemController({required this.repository, required this.session, required this.analytics});

  final ItemsRepository repository;
  final SaleSession session;
  final Analytics analytics;

  int? nextNumber;
  ItemDraft draft = const ItemDraft();
  bool busy = false;

  List<Owner> get owners => session.owners;
  Owner? get owner => session.owner(draft.ownerId);
  bool get canSave => draft.isValid && !busy && nextNumber != null;

  @override
  Future<void> fetch() async {
    await session.refresh();
    final id = session.saleId;
    if (id == null) return;
    nextNumber = await repository.nextNumber(id);
  }

  void setTitle(String v) {
    draft = draft.copyWith(title: v);
    notify();
  }

  void setPrice(String v) {
    draft = draft.copyWith(price: v);
    notify();
  }

  void selectOwner(String id) {
    draft = draft.copyWith(ownerId: id);
    notify();
  }

  /// Saves the item. Answers it, or null when it didn't go through (the banner says why).
  Future<Item?> save() async {
    final id = session.saleId;
    final cents = draft.priceCents;
    if (id == null || !draft.isValid || busy || cents == null) return null;
    busy = true;
    notify();
    try {
      final item = await repository.add(id, title: draft.cleanTitle, priceCents: cents, ownerId: draft.ownerId!);
      analytics.track(Events.itemAdded);
      nextNumber = item.number + 1;
      draft = draft.cleared();
      return item;
    } on AppFailure catch (e) {
      fail(e);
      return null;
    } finally {
      busy = false;
      notify();
    }
  }
}
