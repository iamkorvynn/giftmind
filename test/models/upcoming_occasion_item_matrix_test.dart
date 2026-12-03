import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/occasion.dart';
import 'package:giftmind/models/occasion_type.dart';
import 'package:giftmind/models/upcoming_occasion_item.dart';

void main() {
  group('UpcomingOccasionItem countdownLabel matrix', () {
    const cases = [
      (0, 'Today!', true, true, true),
      (1, 'Tomorrow', false, true, true),
      (2, 'In 2 days', false, true, true),
      (7, 'In 7 days', false, true, true),
      (8, 'In 8 days', false, false, true),
      (30, 'In 30 days', false, false, true),
      (31, 'In 31 days', false, false, false),
    ];

    for (final (days, label, isToday, is7, is30) in cases) {
      test('daysUntil=$days -> "$label", 7d=$is7, 30d=$is30', () {
        final item = UpcomingOccasionItem(
          occasion: const Occasion(
            id: 1,
            title: 'Event',
            type: OccasionType.custom,
            dateMillis: 0,
            createdAtMillis: 0,
          ),
          nextOccurrenceLocal: DateTime(2026, 12, 3).add(Duration(days: days)),
          daysUntil: days,
        );
        expect(item.countdownLabel, label);
        expect(item.isToday, isToday);
        expect(item.isWithin7Days, is7);
        expect(item.isWithin30Days, is30);
      });
    }
  });
}
