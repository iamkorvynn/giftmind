import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/app_constants.dart';
import 'package:giftmind/utils/currency_utils.dart';

void main() {
  group('CurrencyUtils formatting matrix', () {
    const amounts = [0.0, 1.5, 42.0, 99.99, 1250.5, 99999.0];

    for (final symbol in AppConstants.supportedCurrencies) {
      for (final amount in amounts) {
        test('format($amount, symbol: "$symbol") contains symbol and 2 decimals', () {
          final formatted = CurrencyUtils.format(amount, symbol: symbol);
          expect(formatted, startsWith(symbol));
          expect(formatted, matches(r'\.\d{2}$'));
        });
      }
    }
  });
}
