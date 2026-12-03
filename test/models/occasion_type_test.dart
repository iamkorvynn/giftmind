import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion_type.dart';

void main() {
  group('OccasionType', () {
    test('fromKey parses valid keys and defaults to custom', () {
      expect(OccasionType.fromKey('birthday'), OccasionType.birthday);
      expect(OccasionType.fromKey('ANNIVERSARY'), OccasionType.anniversary);
      expect(OccasionType.fromKey('custom'), OccasionType.custom);
      expect(OccasionType.fromKey(null), OccasionType.custom);
      expect(OccasionType.fromKey('other'), OccasionType.custom);
    });

    test('labels are human-readable', () {
      expect(OccasionType.birthday.label, 'Birthday');
      expect(OccasionType.anniversary.label, 'Anniversary');
      expect(OccasionType.custom.label, 'Custom');
    });
  });
}
