import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/services/timezone_service.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  group('TimezoneService edge cases', () {
    test('handles repeated ensureInitialized calls idempotently', () {
      TimezoneService.ensureInitialized();
      TimezoneService.ensureInitialized();
      expect(tz.timeZoneDatabase.locations, isNotEmpty);
    });

    test('toLocalTz preserves exact year, month, day, hour, and minute', () {
      final result = TimezoneService.toLocalTz(DateTime(2026, 12, 25, 9, 15));
      expect(result.year, 2026);
      expect(result.month, 12);
      expect(result.day, 25);
      expect(result.hour, 9);
      expect(result.minute, 15);
    });

    test('resolveLocalLocation falls back cleanly for unusual timezone offsets', () {
      final location = TimezoneService.resolveLocalLocation(
        nowOverride: DateTime.utc(2026, 12, 3),
      );
      expect(location, isNotNull);
    });
  });
}
