import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/person.dart';

void main() {
  group('Person edge cases', () {
    test('trims whitespace on name, notes, and relationship during serialization', () {
      const person = Person(
        name: '  Maya Lin  ',
        birthdayMillis: 5000,
        relationship: '  Colleague  ',
        notes: '  Architect  ',
        plannedBudget: 85.5,
        createdAtMillis: 1000,
      );
      final map = person.toMap();
      expect(map['name'], 'Maya Lin');
      expect(map['relationship'], 'Colleague');
      expect(map['notes'], 'Architect');
      expect(Person.fromMap(map).name, 'Maya Lin');
    });

    test('equality and hashCode reflect all properties', () {
      const a = Person(
        id: 1,
        name: 'A',
        birthdayMillis: 10,
        relationship: 'Friend',
        notes: 'N',
        plannedBudget: 20,
        createdAtMillis: 30,
      );
      const b = Person(
        id: 1,
        name: 'A',
        birthdayMillis: 10,
        relationship: 'Friend',
        notes: 'N',
        plannedBudget: 20,
        createdAtMillis: 30,
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a.copyWith(notes: 'Changed'), isNot(equals(b)));
      expect(a.copyWith(birthdayMillis: 99), isNot(equals(b)));
      expect(a.copyWith(relationship: 'Family'), isNot(equals(b)));
    });

    test('initials handles unicode, lowercase, and multiple spaces', () {
      const p1 = Person(
        name: '  elena   rostova ',
        birthdayMillis: 0,
        relationship: 'Friend',
        createdAtMillis: 0,
      );
      const p2 = Person(
        name: 'áron',
        birthdayMillis: 0,
        relationship: 'Friend',
        createdAtMillis: 0,
      );
      expect(p1.initials, 'ER');
      expect(p2.initials, 'Á');
    });

    test('fromMap handles missing optional columns gracefully', () {
      final decoded = Person.fromMap({
        'id': 9,
        'name': 'Kai',
        'birthday_millis': 123,
        'created_at_millis': 456,
      });
      expect(decoded.id, 9);
      expect(decoded.relationship, 'Other');
      expect(decoded.notes, '');
      expect(decoded.plannedBudget, 0.0);
    });

    test('toMap omits null id and includes non-null id', () {
      const unsaved = Person(
        name: 'NoId',
        birthdayMillis: 1,
        relationship: 'Other',
        createdAtMillis: 1,
      );
      expect(unsaved.toMap().containsKey('id'), isFalse);
      expect(unsaved.copyWith(id: 42).toMap()['id'], 42);
    });
  });
}
