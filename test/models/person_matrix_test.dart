import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/person.dart';

void main() {
  group('Person initials and budget clamping matrix', () {
    const initialCases = [
      ('Alice', 'A'),
      ('Alice Bob', 'AB'),
      ('Alice middle Bob', 'AB'),
      ('  charlie  ', 'C'),
      ('  ', '?'),
      ('Zoe Kim-Park', 'ZK'),
    ];

    for (final (name, expected) in initialCases) {
      test('initials("$name") == "$expected"', () {
        final p = Person(
          name: name,
          birthdayMillis: 0,
          relationship: 'Friend',
          createdAtMillis: 0,
        );
        expect(p.initials, expected);
      });
    }

    const budgetCases = [(-100.0, 0.0), (-0.01, 0.0), (0.0, 0.0), (75.5, 75.5)];
    for (final (raw, expected) in budgetCases) {
      test('toMap clamps plannedBudget=$raw to $expected', () {
        final p = Person(
          name: 'Test',
          birthdayMillis: 0,
          relationship: 'Other',
          plannedBudget: raw,
          createdAtMillis: 0,
        );
        expect(p.toMap()['planned_budget'], expected);
      });
    }
  });
}
