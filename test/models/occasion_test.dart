import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';

void main() {
  group('Occasion', () {
    final occasion = Occasion(
      id: 4,
      personId: 1,
      title: 'Wedding Anniversary',
      type: OccasionType.anniversary,
      dateMillis: DateTime.utc(2020, 6, 15).millisecondsSinceEpoch,
      plannedBudget: 250.0,
      isAutoBirthday: false,
      notes: 'Dinner + flowers',
      createdAtMillis: DateTime.utc(2026, 12, 3).millisecondsSinceEpoch,
    );

    test('toMap and fromMap roundtrip preserves all fields', () {
      final decoded = Occasion.fromMap(occasion.toMap());
      expect(decoded, equals(occasion));
    });

    test('isStandalone reflects whether personId is null', () {
      expect(occasion.isStandalone, isFalse);
      final standalone = occasion.copyWith(clearPersonId: true);
      expect(standalone.isStandalone, isTrue);
    });

    test('clamps negative plannedBudget to zero', () {
      final neg = occasion.copyWith(plannedBudget: -99);
      expect(neg.toMap()['planned_budget'], 0.0);
      expect(
        Occasion.fromMap({...occasion.toMap(), 'planned_budget': -1}).plannedBudget,
        0.0,
      );
    });

    test('serializes isAutoBirthday boolean as 1 and 0', () {
      expect(occasion.toMap()['is_auto_birthday'], 0);
      final auto = occasion.copyWith(isAutoBirthday: true);
      expect(auto.toMap()['is_auto_birthday'], 1);
      expect(Occasion.fromMap(auto.toMap()).isAutoBirthday, isTrue);
    });
  });
}
