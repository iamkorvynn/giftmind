import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';

void main() {
  group('Occasion edge cases', () {
    test('toMap omits null id and trims title and notes', () {
      const occ = Occasion(
        title: '  Housewarming  ',
        type: OccasionType.custom,
        dateMillis: 1000,
        notes: '  Bring dessert  ',
        createdAtMillis: 500,
      );
      final map = occ.toMap();
      expect(map.containsKey('id'), isFalse);
      expect(map['title'], 'Housewarming');
      expect(map['notes'], 'Bring dessert');
      expect(map['person_id'], isNull);
    });

    test('fromMap handles missing optional columns cleanly', () {
      final decoded = Occasion.fromMap({
        'title': 'Gala',
        'type': 'custom',
        'date_millis': 2000,
        'created_at_millis': 1000,
      });
      expect(decoded.isStandalone, isTrue);
      expect(decoded.isAutoBirthday, isFalse);
      expect(decoded.plannedBudget, 0.0);
      expect(decoded.notes, '');
    });

    test('copyWith clearId and clearPersonId work independently', () {
      const occ = Occasion(
        id: 7,
        personId: 3,
        title: 'Anniversary',
        type: OccasionType.anniversary,
        dateMillis: 1000,
        plannedBudget: 100,
        createdAtMillis: 500,
      );
      final withoutPerson = occ.copyWith(clearPersonId: true);
      expect(withoutPerson.id, 7);
      expect(withoutPerson.personId, isNull);
      expect(withoutPerson.isStandalone, isTrue);

      final withoutId = occ.copyWith(clearId: true);
      expect(withoutId.id, isNull);
      expect(withoutId.personId, 3);
    });

    test('equality and hashCode compare all fields', () {
      const a = Occasion(
        id: 1,
        personId: 2,
        title: 'Birthday',
        type: OccasionType.birthday,
        dateMillis: 500,
        plannedBudget: 50,
        isAutoBirthday: true,
        notes: 'Cake',
        createdAtMillis: 100,
      );
      final b = a.copyWith();
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a.copyWith(isAutoBirthday: false), isNot(equals(b)));
    });
  });
}
