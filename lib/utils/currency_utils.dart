import 'package:intl/intl.dart';

import 'app_constants.dart';

/// Currency formatting and non-negative amount parsing helpers.
class CurrencyUtils {
  CurrencyUtils._();

  /// Formats [amount] with two decimal places using [symbol].
  static String format(
    double amount, {
    String symbol = AppConstants.defaultCurrencySymbol,
  }) {
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  /// Parses an optional numeric input string into a non-negative double.
  ///
  /// Blank input returns `0.0`. Negative or invalid numbers return `null`.
  static double? parseOptionalNonNegative(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return 0.0;
    final sanitized = trimmed.replaceAll(',', '');
    final parsed = double.tryParse(sanitized);
    if (parsed == null || parsed.isNaN || parsed.isInfinite || parsed < 0) {
      return null;
    }
    return parsed;
  }
}
