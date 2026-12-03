import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';

void main() {
  group('Occasion type and budget matrix', () {
    for (final type in OccasionType.values) {
      test('roundtrips OccasionType.${type.name}', () {
        final occ = Occasion(
          id: 1,
          title: 'Event ${type.label}',
          type: type,
          dateMillis: 1000,
          plannedBudget: 50.0,
          createdAtMillis: 500,
        );
        expect(Occasion.fromMap(occ.toMap()), equals(occ));
      });
    }

    const budgetCases = [(-10.0, 0.0), (0.0, 0.0), (125.0, 125.0)];
    for (final (raw, expected) in budgetCases) {
      test('toMap clamps occasion budget $raw -> $expected', () {
        final occ = Occasion(
          title: 'Event',
          type: OccasionType.custom,
          dateMillis: 0,
          plannedBudget: raw,
          createdAtMillis: 0,
        );
        expect(occ.toMap()['planned_budget'], expected);
      });
    }
  });
}
