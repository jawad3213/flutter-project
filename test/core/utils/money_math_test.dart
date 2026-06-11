import 'package:flutter_project/core/utils/money_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MoneyMath', () {
    test('normalizes floating point artifacts to minor units', () {
      expect(MoneyMath.add(0.1, 0.2), 0.3);
      expect(MoneyMath.subtract(10, 0.01), 9.99);
    });

    test('rounds values to two decimal places', () {
      expect(MoneyMath.normalize(12.345), 12.35);
      expect(MoneyMath.normalize(12.344), 12.34);
    });
  });
}
