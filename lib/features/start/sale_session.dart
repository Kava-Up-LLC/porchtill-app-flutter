import 'package:flutter/foundation.dart';

import '../../core/local_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/sale_header.dart';
import '../owners/data/owner.dart';
import 'data/sale_repository.dart';

/// The sale this phone is in, shared by every screen: its id, name, code, the phones in it and
/// the owners. Starts from what the phone remembers and is filled in by `sale.get`.
class SaleSession extends ChangeNotifier {
  SaleSession({required this.store, required this.sales}) : name = store.saleName ?? '', code = store.saleCode ?? '';

  final LocalStore store;
  final SaleRepository sales;

  String name;
  String code;
  List<String> members = const [];
  List<Owner> owners = const [];

  String? get saleId => store.saleId;
  String? get myName => store.myName;
  bool get hasSale => store.saleId != null;
  bool get canAddOwner => owners.length < AppColors.stickers.length;

  /// Reads the sale again. Throws `AppFailure`.
  Future<void> refresh() async {
    final id = saleId;
    if (id == null) return;
    final info = await sales.get(id);
    name = info.name;
    code = info.code;
    members = info.members;
    owners = info.owners;
    await store.saveSaleInfo(name: name, code: code);
    notifyListeners();
  }

  /// Creates the sale; this phone becomes its first member. Throws `AppFailure`.
  Future<void> start({required String myName, required String saleName}) async {
    final r = await sales.create(myName: myName, saleName: saleName);
    await store.saveSale(
      saleId: r.saleId,
      myName: myName,
      name: saleName.isEmpty ? 'Garage sale' : saleName,
      code: r.code,
    );
    name = store.saleName ?? '';
    code = r.code;
    members = [myName];
    owners = const [];
    notifyListeners();
  }

  /// Joins the sale with [code]. Throws `AppFailure`.
  Future<void> join({required String code, required String myName, required String saleName}) async {
    final id = await sales.join(code: code, myName: myName);
    await store.saveSale(saleId: id, myName: myName, name: saleName, code: code);
    name = saleName;
    this.code = code;
    notifyListeners();
    try {
      await refresh();
    } catch (_) {
      // The Items screen reads it again and shows its own banner.
    }
  }

  void setOwners(List<Owner> list) {
    owners = list;
    notifyListeners();
  }

  Owner? owner(String? id) {
    for (final o in owners) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// The member avatars: a member who is also an owner wears that owner's color.
  List<MemberDot> get memberDots => [
    for (var i = 0; i < members.length; i++)
      (
        name: members[i],
        color:
            owners.where((o) => o.name.toLowerCase() == members[i].toLowerCase()).map((o) => o.color).firstOrNull ??
            AppColors.stickers[i % AppColors.stickers.length],
      ),
  ];
}
