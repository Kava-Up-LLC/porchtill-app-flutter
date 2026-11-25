import 'package:intl/intl.dart';

/// Money is integer cents everywhere (AGENTS.md rule 6). This is the only place it becomes text.
abstract final class Money {
  static const maxCents = 9999999; // $99,999.99
  static final _whole = NumberFormat('#,##0', 'en_US');
  static final _cents = NumberFormat('#,##0.00', 'en_US');

  /// 1500 → "$15", 250 → "$2.50", 123456 → "$1,234.56". No decimals when whole.
  static String format(int cents) {
    final sign = cents < 0 ? '-' : '';
    final c = cents.abs();
    final text = c % 100 == 0 ? _whole.format(c ~/ 100) : _cents.format(c / 100);
    return '$sign\$$text';
  }

  /// What a person types in the Price field → cents, or null when it isn't a price.
  /// Accepts "40", "2.5", "2.50", "$40", "1,250". At most two decimals; 0.01 to 99,999.99.
  static int? parse(String text) {
    final t = text.trim().replaceAll(r'$', '').replaceAll(',', '').trim();
    final m = RegExp(r'^(\d{0,5})(?:\.(\d{0,2}))?$').firstMatch(t);
    if (m == null || !RegExp(r'\d').hasMatch(t)) return null;
    final whole = int.parse(m.group(1)!.isEmpty ? '0' : m.group(1)!);
    final cents = whole * 100 + int.parse((m.group(2) ?? '').padRight(2, '0'));
    return cents >= 1 && cents <= maxCents ? cents : null;
  }
}
