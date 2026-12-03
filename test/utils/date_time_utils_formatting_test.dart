import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/utils/date_time_utils.dart';

void main() {
  group('DateTimeUtils formatting and month clamping', () {
    const monthNames = [
      (1, 'Jan'),
      (2, 'Feb'),
      (3, 'Mar'),
      (4, 'Apr'),
      (5, 'May'),
      (6, 'Jun'),
      (7, 'Jul'),
      (8, 'Aug'),
      (9, 'Sep'),
      (10, 'Oct'),
      (11, 'Nov'),
      (12, 'Dec'),
    ];

    for (final (month, abbr) in monthNames) {
      test('formatMonthYear and formatMonthDay include $abbr for month $month', () {
        expect(DateTimeUtils.formatMonthYear(2026, month), contains(abbr));
        expect(DateTimeUtils.formatMonthDay(DateTime(2026, month, 10)), contains(abbr));
      });
    }

    final clampCases = [
      (2026, 2, 30, DateTime(2026, 2, 28)),
      (2028, 2, 30, DateTime(2028, 2, 29)),
      (2026, 4, 31, DateTime(2026, 4, 30)),
      (2026, 6, 31, DateTime(2026, 6, 30)),
      (2026, 9, 31, DateTime(2026, 9, 30)),
      (2026, 11, 31, DateTime(2026, 11, 30)),
    ];

    for (final (y, m, d, expected) in clampCases) {
      test('resolveYearlyDate($y, $m, $d) clamps to $expected', () {
        expect(DateTimeUtils.resolveYearlyDate(y, m, d), expected);
      });
    }
  });
}
