import 'package:flutter/foundation.dart';

import '../../core/errors.dart';
import 'sale_session.dart';

/// The small sheet before a sale exists: "Your name" and "Sale name".
class StartSaleController extends ChangeNotifier {
  StartSaleController({required this.session});

  final SaleSession session;

  String myName = '';
  String saleName = '';
  bool busy = false;
  AppFailure? failure;

  String get cleanMyName => myName.trim().replaceAll(RegExp(r'\s+'), ' ');
  String get cleanSaleName => saleName.trim().replaceAll(RegExp(r'\s+'), ' ');
  bool get canStart => cleanMyName.isNotEmpty && cleanMyName.length <= 20 && cleanSaleName.length <= 30 && !busy;

  void setMyName(String v) {
    myName = v;
    notifyListeners();
  }

  void setSaleName(String v) {
    saleName = v;
    notifyListeners();
  }

  /// True when the sale was created.
  Future<bool> start() async {
    if (!canStart) return false;
    busy = true;
    failure = null;
    notifyListeners();
    try {
      await session.start(myName: cleanMyName, saleName: cleanSaleName);
      return true;
    } on AppFailure catch (e) {
      failure = e;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
