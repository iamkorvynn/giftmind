import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/validators.dart';

void main() {
  group('Validators fieldName matrix', () {
    const fieldNames = ['Name', 'Gift title', 'Occasion title', 'Custom relationship'];
    for (final field in fieldNames) {
      test('requiredText("$field") returns expected message on empty string', () {
        expect(Validators.requiredText('', fieldName: field), '$field is required');
      });
    }

    const amountFields = ['Price', 'Planned budget'];
    for (final field in amountFields) {
      test('optionalNonNegativeAmount("$field") returns expected message on negative', () {
        expect(
          Validators.optionalNonNegativeAmount('-1', fieldName: field),
          '$field must be 0 or greater',
        );
      });
    }
  });
}
