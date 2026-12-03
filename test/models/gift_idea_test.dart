import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';

void main() {
  group('GiftIdea', () {
    final baseGift = GiftIdea(
      id: 7,
      personId: 2,
      occasionId: 3,
      title: 'Matcha Whisk Set',
      estimatedPrice: 38.50,
      storeOrLink: 'Local Tea House',
      status: GiftStatus.idea,
      notes: 'Ceramic bowl preferred',
      createdAtMillis: DateTime.utc(2026, 12, 3).millisecondsSinceEpoch,
    );

    test('toMap and fromMap roundtrip preserves fields', () {
      final decoded = GiftIdea.fromMap(baseGift.toMap());
      expect(decoded, equals(baseGift));
    });

    test('clamps negative estimatedPrice to zero', () {
      final neg = baseGift.copyWith(estimatedPrice: -15.0);
      expect(neg.toMap()['estimated_price'], 0.0);
      expect(
        GiftIdea.fromMap({...baseGift.toMap(), 'estimated_price': -4}).estimatedPrice,
        0.0,
      );
    });

    test('hasPrice is false when price is zero', () {
      expect(baseGift.hasPrice, isTrue);
      expect(baseGift.copyWith(estimatedPrice: 0).hasPrice, isFalse);
    });

    test('advanceStatus moves idea -> bought -> given and sets givenAtMillis', () {
      final bought = baseGift.advanceStatus(nowMillis: 1000);
      expect(bought.status, GiftStatus.bought);
      expect(bought.givenAtMillis, isNull);
      expect(bought.countsTowardSpent, isTrue);

      final given = bought.advanceStatus(nowMillis: 2000);
      expect(given.status, GiftStatus.given);
      expect(given.givenAtMillis, 2000);
      expect(given.countsTowardSpent, isTrue);

      final terminal = given.advanceStatus(nowMillis: 3000);
      expect(terminal, equals(given));
    });

    test('clears givenAtMillis when status is not given', () {
      final giftWithStaleDate = GiftIdea(
        id: 1,
        personId: 1,
        title: 'Book',
        status: GiftStatus.bought,
        givenAtMillis: 9999,
        createdAtMillis: 100,
      );
      expect(giftWithStaleDate.toMap()['given_at_millis'], isNull);
      expect(
        GiftIdea.fromMap({
          ...giftWithStaleDate.toMap(),
          'given_at_millis': 9999,
        }).givenAtMillis,
        isNull,
      );
    });

    test('copyWith clearOccasionId removes occasionId', () {
      final cleared = baseGift.copyWith(clearOccasionId: true);
      expect(cleared.occasionId, isNull);
    });
  });
}
