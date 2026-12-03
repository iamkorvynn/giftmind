import 'currency_utils.dart';

/// Form field validators for GiftMind.
class Validators {
  Validators._();

  /// Ensures a required text field is non-empty after trimming.
  static String? requiredText(
    String? value, {
    String fieldName = 'This field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates an optional non-negative monetary amount.
  ///
  /// Blank input is valid (treated as 0). Negative or non-numeric input returns
  /// a descriptive error string.
  static String? optionalNonNegativeAmount(
    String? value, {
    String fieldName = 'Amount',
  }) {
    final parsed = CurrencyUtils.parseOptionalNonNegative(value);
    if (parsed == null) {
      return '$fieldName must be 0 or greater';
    }
    return null;
  }
}
