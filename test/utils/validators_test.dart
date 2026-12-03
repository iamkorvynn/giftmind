import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/validators.dart';

void main() {
  group('Validators', () {
    test('requiredText rejects null or whitespace and accepts text', () {
      expect(Validators.requiredText(null, fieldName: 'Name'), 'Name is required');
      expect(Validators.requiredText('   ', fieldName: 'Name'), 'Name is required');
      expect(Validators.requiredText('Alice', fieldName: 'Name'), isNull);
    });

    test('optionalNonNegativeAmount accepts blank or >= 0 and rejects negatives', () {
      expect(Validators.optionalNonNegativeAmount('', fieldName: 'Price'), isNull);
      expect(Validators.optionalNonNegativeAmount('0', fieldName: 'Price'), isNull);
      expect(Validators.optionalNonNegativeAmount('25.5', fieldName: 'Price'), isNull);
      expect(
        Validators.optionalNonNegativeAmount('-1', fieldName: 'Price'),
        'Price must be 0 or greater',
      );
      expect(
        Validators.optionalNonNegativeAmount('xyz', fieldName: 'Price'),
        'Price must be 0 or greater',
      );
    });
  });
}
