import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/services/timezone_service.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  group('TimezoneService', () {
    test('ensureInitialized populates timezone database and sets tz.local', () {
      TimezoneService.ensureInitialized();
      expect(tz.timeZoneDatabase.locations, isNotEmpty);
      expect(tz.local, isNotNull);
    });

    test('resolveLocalLocation matches UTC when offset is zero', () {
      final loc = TimezoneService.resolveLocalLocation(
        nowOverride: DateTime.utc(2026, 12, 3, 9, 0),
      );
      expect(loc.currentTimeZone.offset, Duration.zero);
    });

    test('toLocalTz converts local DateTime to tz.TZDateTime in tz.local', () {
      final tzDt = TimezoneService.toLocalTz(DateTime(2026, 12, 3, 9, 0));
      expect(tzDt.year, 2026);
      expect(tzDt.month, 12);
      expect(tzDt.day, 3);
      expect(tzDt.hour, 9);
      expect(tzDt.location, tz.local);
    });
  });
}
