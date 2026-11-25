import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// What the phone remembers (spec §2 rule 1): who it is, and which sale it is in.
/// The sale name and code are kept too, so the header can say where you are even before the
/// first answer from the cloud lands. Items, owners and totals are never kept: always online.
abstract interface class LocalStore {
  String get deviceId;
  String? get saleId;
  String? get myName;
  String? get saleName;
  String? get saleCode;
  Future<void> saveSale({required String saleId, required String myName, String? name, String? code});
  Future<void> saveSaleInfo({required String name, required String code});
}

class PrefsStore implements LocalStore {
  PrefsStore._(this._prefs, this.deviceId);

  static Future<PrefsStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString('device_id');
    if (id == null) {
      id = const Uuid().v4();
      await prefs.setString('device_id', id);
    }
    return PrefsStore._(prefs, id);
  }

  final SharedPreferences _prefs;

  @override
  final String deviceId;

  @override
  String? get saleId => _prefs.getString('sale_id');
  @override
  String? get myName => _prefs.getString('my_name');
  @override
  String? get saleName => _prefs.getString('sale_name');
  @override
  String? get saleCode => _prefs.getString('sale_code');

  @override
  Future<void> saveSale({required String saleId, required String myName, String? name, String? code}) async {
    await _prefs.setString('sale_id', saleId);
    await _prefs.setString('my_name', myName);
    if (name != null && code != null) await saveSaleInfo(name: name, code: code);
  }

  @override
  Future<void> saveSaleInfo({required String name, required String code}) async {
    await _prefs.setString('sale_name', name);
    await _prefs.setString('sale_code', code);
  }
}

/// For tests: nothing leaves memory.
class MemoryStore implements LocalStore {
  MemoryStore({this.deviceId = 'device-test-0001', this.saleId, this.myName, this.saleName, this.saleCode});

  @override
  final String deviceId;
  @override
  String? saleId;
  @override
  String? myName;
  @override
  String? saleName;
  @override
  String? saleCode;

  @override
  Future<void> saveSale({required String saleId, required String myName, String? name, String? code}) async {
    this.saleId = saleId;
    this.myName = myName;
    if (name != null) saleName = name;
    if (code != null) saleCode = code;
  }

  @override
  Future<void> saveSaleInfo({required String name, required String code}) async {
    saleName = name;
    saleCode = code;
  }
}
