import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/gift_status.dart';

void main() {
  group('GiftStatus', () {
    test('fromKey parses valid keys and falls back to idea', () {
      expect(GiftStatus.fromKey('idea'), GiftStatus.idea);
      expect(GiftStatus.fromKey('BOUGHT'), GiftStatus.bought);
      expect(GiftStatus.fromKey(' given '), GiftStatus.given);
      expect(GiftStatus.fromKey(null), GiftStatus.idea);
      expect(GiftStatus.fromKey('unknown'), GiftStatus.idea);
    });

    test('nextStatus advances idea -> bought -> given -> null', () {
      expect(GiftStatus.idea.nextStatus, GiftStatus.bought);
      expect(GiftStatus.bought.nextStatus, GiftStatus.given);
      expect(GiftStatus.given.nextStatus, isNull);
    });

    test('countsTowardSpent is true only for bought and given', () {
      expect(GiftStatus.idea.countsTowardSpent, isFalse);
      expect(GiftStatus.bought.countsTowardSpent, isTrue);
      expect(GiftStatus.given.countsTowardSpent, isTrue);
    });
  });
}
