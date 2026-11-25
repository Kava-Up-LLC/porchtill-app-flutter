import 'package:flutter/foundation.dart';

import '../../core/appambit/analytics.dart';
import '../../core/errors.dart';
import '../../core/sale_code.dart';
import 'data/sale_repository.dart';
import 'sale_session.dart';

enum PeekState { none, looking, found, notFound }

/// Join a sale (F1): six code boxes, your name, the preview card, Join sale.
class JoinController extends ChangeNotifier {
  JoinController({required this.sales, required this.session, required this.analytics});

  final SaleRepository sales;
  final SaleSession session;
  final Analytics analytics;

  String code = '';
  String name = '';
  PeekState peekState = PeekState.none;
  SalePeek? peek;
  bool busy = false;
  AppFailure? failure;
  bool _disposed = false;

  String get cleanName => name.trim().replaceAll(RegExp(r'\s+'), ' ');
  bool get canJoin => peekState == PeekState.found && cleanName.isNotEmpty && cleanName.length <= 20 && !busy;

  void setName(String v) {
    name = v;
    _notify();
  }

  /// Every key in the code boxes. Once all six are in, the sale is looked up.
  Future<void> setCode(String v) async {
    code = SaleCode.clean(v);
    peek = null;
    failure = null;
    peekState = PeekState.none;
    _notify();
    if (SaleCode.isComplete(code)) await lookUp();
  }

  Future<void> lookUp() async {
    final asked = code;
    peekState = PeekState.looking;
    failure = null;
    _notify();
    try {
      final p = await sales.peek(asked);
      if (asked != code) return; // the code changed while we were asking
      peek = p;
      peekState = PeekState.found;
    } on AppFailure catch (e) {
      if (asked != code) return;
      if (e.kind == FailureKind.notFound || e.kind == FailureKind.badInput) {
        peekState = PeekState.notFound;
      } else {
        peekState = PeekState.none;
        failure = e;
      }
    }
    _notify();
  }

  /// True when this phone is now in the sale.
  Future<bool> join() async {
    if (!canJoin) return false;
    busy = true;
    failure = null;
    _notify();
    try {
      await session.join(code: code, myName: cleanName, saleName: peek!.name);
      analytics.track(Events.saleJoined);
      return true;
    } on AppFailure catch (e) {
      if (e.kind == FailureKind.notFound) {
        peekState = PeekState.notFound;
      } else {
        failure = e;
      }
      return false;
    } finally {
      busy = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
