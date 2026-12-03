import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/currency_utils.dart';

void main() {
  group('CurrencyUtils', () {
    test('format renders two decimal places with currency symbol', () {
      expect(CurrencyUtils.format(42.5), r'$42.50');
      expect(CurrencyUtils.format(0), r'$0.00');
      expect(CurrencyUtils.format(100, symbol: '€'), '€100.00');
    });

    test('parseOptionalNonNegative returns 0 for empty and null for invalid or negative', () {
      expect(CurrencyUtils.parseOptionalNonNegative(''), 0.0);
      expect(CurrencyUtils.parseOptionalNonNegative('   '), 0.0);
      expect(CurrencyUtils.parseOptionalNonNegative(null), 0.0);
      expect(CurrencyUtils.parseOptionalNonNegative('49.99'), 49.99);
      expect(CurrencyUtils.parseOptionalNonNegative('1,200.50'), 1200.50);
      expect(CurrencyUtils.parseOptionalNonNegative('-5'), isNull);
      expect(CurrencyUtils.parseOptionalNonNegative('abc'), isNull);
    });
  });
}
