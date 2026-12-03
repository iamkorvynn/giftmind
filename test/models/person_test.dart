import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/person.dart';

void main() {
  group('Person', () {
    final basePerson = Person(
      id: 1,
      name: 'Alice Johnson',
      birthdayMillis: DateTime.utc(1995, 5, 14).millisecondsSinceEpoch,
      relationship: 'Friend',
      notes: 'Loves ceramics',
      plannedBudget: 120.0,
      createdAtMillis: DateTime.utc(2026, 12, 3).millisecondsSinceEpoch,
    );

    test('computes initials for single, multi-word, and blank names', () {
      expect(basePerson.initials, 'AJ');
      expect(basePerson.copyWith(name: 'Maya').initials, 'M');
      expect(basePerson.copyWith(name: '  ').initials, '?');
      expect(basePerson.copyWith(name: 'Mary Jane Watson').initials, 'MW');
    });

    test('detects custom vs preset relationships', () {
      expect(basePerson.hasCustomRelationship, isFalse);
      expect(
        basePerson.copyWith(relationship: 'Mentor').hasCustomRelationship,
        isTrue,
      );
    });

    test('toMap and fromMap roundtrip preserves all fields', () {
      final map = basePerson.toMap();
      final decoded = Person.fromMap(map);
      expect(decoded, equals(basePerson));
    });

    test('toMap and fromMap clamp negative plannedBudget to zero', () {
      final negative = basePerson.copyWith(plannedBudget: -25.0);
      expect(negative.toMap()['planned_budget'], 0.0);
      expect(
        Person.fromMap({...basePerson.toMap(), 'planned_budget': -10}).plannedBudget,
        0.0,
      );
    });

    test('copyWith can clear id and update fields selectively', () {
      final updated = basePerson.copyWith(
        clearId: true,
        name: 'Bob',
        plannedBudget: 50,
      );
      expect(updated.id, isNull);
      expect(updated.name, 'Bob');
      expect(updated.plannedBudget, 50);
      expect(updated.relationship, 'Friend');
    });
  });
}
