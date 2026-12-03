import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';

void main() {
  group('GiftIdea price and status matrix', () {
    const priceCases = [
      (-50.0, 0.0, false),
      (0.0, 0.0, false),
      (0.01, 0.01, true),
      (49.99, 49.99, true),
    ];

    for (final (raw, expectedStored, expectedHasPrice) in priceCases) {
      test('price=$raw -> stored=$expectedStored, hasPrice=$expectedHasPrice', () {
        final gift = GiftIdea(
          personId: 1,
          title: 'Item',
          estimatedPrice: raw,
          createdAtMillis: 0,
        );
        expect(gift.toMap()['estimated_price'], expectedStored);
        expect(gift.hasPrice, expectedHasPrice);
      });
    }

    for (final status in GiftStatus.values) {
      test('roundtrips status=${status.key}', () {
        final gift = GiftIdea(
          id: 1,
          personId: 1,
          title: 'Item',
          status: status,
          givenAtMillis: status == GiftStatus.given ? 500 : null,
          createdAtMillis: 100,
        );
        expect(GiftIdea.fromMap(gift.toMap()).status, status);
      });
    }
  });
}
