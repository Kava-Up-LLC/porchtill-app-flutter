import 'package:flutter_test/flutter_test.dart';
import 'package:porchtill_app/core/money.dart';

void main() {
  test('format: no decimals when whole, two otherwise', () {
    expect(Money.format(1500), r'$15');
    expect(Money.format(250), r'$2.50');
    expect(Money.format(27700), r'$277');
    expect(Money.format(123456), r'$1,234.56');
    expect(Money.format(0), r'$0');
    expect(Money.format(1), r'$0.01');
  });

  test('parse: what people type in Price', () {
    expect(Money.parse('40'), 4000);
    expect(Money.parse('2.5'), 250);
    expect(Money.parse('2.50'), 250);
    expect(Money.parse(r'$40'), 4000);
    expect(Money.parse(' 1,250 '), 125000);
    expect(Money.parse('.5'), 50);
    expect(Money.parse('40.'), 4000);
    expect(Money.parse('99999.99'), 9999999);
  });

  test('parse: rejects zero, too much, and things that are not prices', () {
    for (final bad in ['', '0', '0.00', '100000', '2.555', 'abc', '-5', '.', r'$', '1.2.3']) {
      expect(Money.parse(bad), isNull, reason: bad);
    }
  });
}
