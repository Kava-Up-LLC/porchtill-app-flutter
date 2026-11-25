import 'package:flutter_test/flutter_test.dart';
import 'package:porchtill_app/core/sale_code.dart';

void main() {
  test('clean: case and spaces do not matter, only code characters, at most 6', () {
    expect(SaleCode.clean('r7k 2q9'), 'R7K2Q9');
    expect(SaleCode.clean(' R7K-2Q9 '), 'R7K2Q9');
    expect(SaleCode.clean('R7K2Q9XYZ'), 'R7K2Q9');
    expect(SaleCode.clean('O0I1L'), '', reason: 'never 0/O/1/I/L');
  });

  test('complete and format', () {
    expect(SaleCode.isComplete('R7K2Q9'), isTrue);
    expect(SaleCode.isComplete('R7K2Q'), isFalse);
    expect(SaleCode.format('R7K2Q9'), 'R7K 2Q9');
  });
}
