import 'package:flutter/foundation.dart';

import '../../core/appambit/analytics.dart';
import '../../core/errors.dart';
import '../start/sale_session.dart';
import 'data/owner.dart';
import 'data/owners_repository.dart';

/// The Add owner sheet (F2): a name and the next free sticker color.
class AddOwnerController extends ChangeNotifier {
  AddOwnerController({required this.repository, required this.session, required this.analytics})
    : colorHex = freeColors(session.owners).firstOrNull;

  final OwnersRepository repository;
  final SaleSession session;
  final Analytics analytics;

  String name = '';
  String? colorHex;
  bool busy = false;

  /// "Mom is already an owner.", or a connection problem.
  String? error;
  AppFailure? failure;

  List<String> get colors => freeColors(session.owners);
  String get cleanName => name.trim().replaceAll(RegExp(r'\s+'), ' ');
  bool get canSave => cleanName.isNotEmpty && cleanName.length <= 20 && colorHex != null && !busy;

  void setName(String v) {
    name = v;
    error = null;
    notifyListeners();
  }

  void pickColor(String hex) {
    colorHex = hex;
    notifyListeners();
  }

  /// True when the owner was added.
  Future<bool> add() async {
    final id = session.saleId;
    if (id == null || !canSave) return false;
    final taken = session.owners.where((o) => o.name.toLowerCase() == cleanName.toLowerCase()).firstOrNull;
    if (taken != null) {
      error = '${taken.name} is already an owner.';
      notifyListeners();
      return false;
    }
    busy = true;
    error = null;
    failure = null;
    notifyListeners();
    try {
      session.setOwners(await repository.add(saleId: id, name: cleanName, colorHex: colorHex!));
      analytics.track(Events.ownerAdded);
      return true;
    } on AppFailure catch (e) {
      if (e.kind == FailureKind.duplicate) {
        error = '$cleanName is already an owner.';
      } else if (e.kind == FailureKind.badInput) {
        // Someone else took that color (or the 7th spot) a moment ago: show what is left.
        try {
          await session.refresh();
        } catch (_) {}
        colorHex = colors.firstOrNull;
        error = colorHex == null ? 'This sale already has 7 owners.' : 'That color was just taken. Pick another.';
      } else {
        failure = e;
      }
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
