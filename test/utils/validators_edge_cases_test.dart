import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/validators.dart';

void main() {
  group('Validators edge cases', () {
    const emptyStrings = [null, '', ' ', '\t', '\n', '   '];
    for (final value in emptyStrings) {
      test('requiredText rejects blank input', () {
        expect(Validators.requiredText(value, fieldName: 'Title'), 'Title is required');
      });
    }

    const validTexts = ['A', 'Maya', '  Bob  ', '🎁 Gift'];
    for (final value in validTexts) {
      test('requiredText accepts "$value"', () {
        expect(Validators.requiredText(value, fieldName: 'Title'), isNull);
      });
    }

    const validAmounts = [null, '', '0', '0.0', '99.99', '1,000'];
    for (final value in validAmounts) {
      test('optionalNonNegativeAmount accepts "$value"', () {
        expect(Validators.optionalNonNegativeAmount(value), isNull);
      });
    }

    const invalidAmounts = ['-1', '-0.5', 'free', 'Infinity'];
    for (final value in invalidAmounts) {
      test('optionalNonNegativeAmount rejects "$value"', () {
        expect(
          Validators.optionalNonNegativeAmount(value, fieldName: 'Budget'),
          'Budget must be 0 or greater',
        );
      });
    }
  });
}
