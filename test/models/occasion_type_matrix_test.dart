import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion_type.dart';

void main() {
  group('OccasionType matrix', () {
    const cases = [
      ('birthday', OccasionType.birthday, 'Birthday'),
      ('BIRTHDAY', OccasionType.birthday, 'Birthday'),
      ('anniversary', OccasionType.anniversary, 'Anniversary'),
      (' Anniversary ', OccasionType.anniversary, 'Anniversary'),
      ('custom', OccasionType.custom, 'Custom'),
      ('unknown', OccasionType.custom, 'Custom'),
      (null, OccasionType.custom, 'Custom'),
    ];

    for (final (raw, expectedType, expectedLabel) in cases) {
      test('fromKey("$raw") -> $expectedType ($expectedLabel)', () {
        final parsed = OccasionType.fromKey(raw);
        expect(parsed, expectedType);
        expect(parsed.label, expectedLabel);
      });
    }
  });
}
