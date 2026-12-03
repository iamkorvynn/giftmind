import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/date_time_utils.dart';

void main() {
  group('DateTimeUtils yearly recurrence across all months', () {
    final ref = DateTime(2026, 6, 15);

    for (var month = 1; month <= 12; month++) {
      test('nextYearlyOccurrence for $month/10 from 2026-06-15', () {
        final next = DateTimeUtils.nextYearlyOccurrence(
          DateTime(1995, month, 10),
          referenceLocal: ref,
        );
        final expectedYear = month < 6 || (month == 6) ? 2027 : 2026;
        expect(next, DateTime(expectedYear, month, 10));
      });

      test('nextYearlyOccurrence for $month/20 from 2026-06-15', () {
        final next = DateTimeUtils.nextYearlyOccurrence(
          DateTime(1995, month, 20),
          referenceLocal: ref,
        );
        final expectedYear = month < 6 ? 2027 : 2026;
        expect(next, DateTime(expectedYear, month, 20));
      });
    }
  });
}
