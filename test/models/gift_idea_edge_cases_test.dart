import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_idea.dart';
import 'package:giftmind/models/gift_status.dart';

void main() {
  group('GiftIdea edge cases', () {
    test('handles URLs and store names with whitespace trimming', () {
      const gift = GiftIdea(
        personId: 1,
        title: '  Mechanical Keyboard  ',
        estimatedPrice: 149.99,
        storeOrLink: '  https://example.com/kb  ',
        notes: '  Tactile switches  ',
        createdAtMillis: 100,
      );
      final map = gift.toMap();
      expect(map['title'], 'Mechanical Keyboard');
      expect(map['store_or_link'], 'https://example.com/kb');
      expect(map['notes'], 'Tactile switches');
    });

    test('status transitions preserve price, title, store, and occasionId', () {
      const idea = GiftIdea(
        id: 5,
        personId: 2,
        occasionId: 9,
        title: 'Headphones',
        estimatedPrice: 199.0,
        storeOrLink: 'AudioStore',
        createdAtMillis: 50,
      );
      final bought = idea.advanceStatus(nowMillis: 500);
      expect(bought.id, 5);
      expect(bought.occasionId, 9);
      expect(bought.estimatedPrice, 199.0);
      expect(bought.storeOrLink, 'AudioStore');

      final given = bought.advanceStatus(nowMillis: 900);
      expect(given.status, GiftStatus.given);
      expect(given.givenAtMillis, 900);
    });

    test('moving status back from Given clears givenAtMillis', () {
      const given = GiftIdea(
        id: 1,
        personId: 1,
        title: 'Scarf',
        status: GiftStatus.given,
        givenAtMillis: 12345,
        createdAtMillis: 10,
      );
      final reverted = given.copyWith(
        status: GiftStatus.bought,
        clearGivenAt: true,
      );
      expect(reverted.status, GiftStatus.bought);
      expect(reverted.givenAtMillis, isNull);
      expect(reverted.toMap()['given_at_millis'], isNull);
    });

    test('fromMap defaults missing fields safely', () {
      final gift = GiftIdea.fromMap({'person_id': 3, 'title': 'Tea'});
      expect(gift.personId, 3);
      expect(gift.title, 'Tea');
      expect(gift.estimatedPrice, 0.0);
      expect(gift.status, GiftStatus.idea);
      expect(gift.hasPrice, isFalse);
      expect(gift.countsTowardSpent, isFalse);
    });

    test('equality and hashCode distinguish all fields', () {
      const a = GiftIdea(
        id: 1,
        personId: 2,
        occasionId: 3,
        title: 'Mug',
        estimatedPrice: 15,
        storeOrLink: 'Shop',
        status: GiftStatus.idea,
        notes: 'Blue',
        createdAtMillis: 100,
      );
      final b = a.copyWith();
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a.copyWith(title: 'Cup'), isNot(equals(b)));
      expect(a.copyWith(estimatedPrice: 20), isNot(equals(b)));
    });
  });
}
