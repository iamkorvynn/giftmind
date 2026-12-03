import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/app_constants.dart';
import 'package:giftmind/utils/currency_utils.dart';

void main() {
  group('CurrencyUtils edge cases', () {
    for (final symbol in AppConstants.supportedCurrencies) {
      test('formats zero and positive values with $symbol', () {
        expect(CurrencyUtils.format(0, symbol: symbol), '${symbol}0.00');
        expect(CurrencyUtils.format(19.9, symbol: symbol), '${symbol}19.90');
      });
    }

    const validInputs = [
      ('', 0.0),
      ('   ', 0.0),
      ('0', 0.0),
      ('0.00', 0.0),
      ('12', 12.0),
      ('12.34', 12.34),
      ('1,500.75', 1500.75),
      ('  45.5  ', 45.5),
    ];

    for (final (raw, expected) in validInputs) {
      test('parseOptionalNonNegative("$raw") returns $expected', () {
        expect(CurrencyUtils.parseOptionalNonNegative(raw), expected);
      });
    }

    const invalidInputs = ['-0.01', '-100', 'abc', 'NaN', 'Infinity', '12.34.56'];

    for (final raw in invalidInputs) {
      test('parseOptionalNonNegative("$raw") returns null', () {
        expect(CurrencyUtils.parseOptionalNonNegative(raw), isNull);
      });
    }
  });
}
