import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_status.dart';

void main() {
  group('GiftStatus matrix', () {
    const keyCases = [
      ('idea', GiftStatus.idea),
      ('IDEA', GiftStatus.idea),
      ('bought', GiftStatus.bought),
      ('  Bought  ', GiftStatus.bought),
      ('given', GiftStatus.given),
      ('GIVEN', GiftStatus.given),
      ('', GiftStatus.idea),
      ('invalid', GiftStatus.idea),
      (null, GiftStatus.idea),
    ];

    for (final (key, expected) in keyCases) {
      test('fromKey("$key") returns $expected', () {
        expect(GiftStatus.fromKey(key), expected);
      });
    }

    test('each status has unique key and non-empty label', () {
      final keys = GiftStatus.values.map((s) => s.key).toSet();
      expect(keys.length, GiftStatus.values.length);
      for (final s in GiftStatus.values) {
        expect(s.label, isNotEmpty);
      }
    });
  });
}
