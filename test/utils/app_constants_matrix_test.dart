import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/app_constants.dart';

void main() {
  group('AppConstants lead time matrix', () {
    const cases = [
      (0, 'On the day'),
      (1, '1 day before'),
      (2, '2 days before'),
      (3, '3 days before'),
      (5, '5 days before'),
      (7, '1 week before'),
      (10, '10 days before'),
      (14, '2 weeks before'),
      (30, '30 days before'),
    ];

    for (final (days, expected) in cases) {
      test('leadTimeLabel($days) == "$expected"', () {
        expect(AppConstants.leadTimeLabel(days), expected);
      });
    }
  });
}
