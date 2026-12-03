import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Initializes the embedded timezone database and resolves the local location.
class TimezoneService {
  TimezoneService._();

  static bool _initialized = false;

  /// Initializes timezone data once and sets [tz.local] from the device's
  /// local offset and timezone name.
  static void ensureInitialized({DateTime? nowOverride}) {
    if (!_initialized) {
      tz_data.initializeTimeZones();
      _initialized = true;
    }
    final location = resolveLocalLocation(nowOverride: nowOverride);
    tz.setLocalLocation(location);
  }

  /// Resolves the best-matching [tz.Location] for [nowOverride ?? DateTime.now()].
  static tz.Location resolveLocalLocation({DateTime? nowOverride}) {
    if (!_initialized) {
      tz_data.initializeTimeZones();
      _initialized = true;
    }
    final now = nowOverride ?? DateTime.now();
    final name = now.timeZoneName;
    final offsetMs = now.timeZoneOffset.inMilliseconds;

    final direct = tz.timeZoneDatabase.locations[name];
    if (direct != null) {
      return direct;
    }

    tz.Location? offsetFallback;
    for (final location in tz.timeZoneDatabase.locations.values) {
      final zone = location.currentTimeZone;
      if (zone.offset.inMilliseconds == offsetMs) {
        if (zone.abbreviation == name) {
          return location;
        }
        offsetFallback ??= location;
      }
    }

    if (offsetFallback != null) {
      return offsetFallback;
    }
    return tz.UTC;
  }

  /// Converts a local [DateTime] into a [tz.TZDateTime] in [tz.local].
  static tz.TZDateTime toLocalTz(DateTime localDateTime) {
    ensureInitialized();
    return tz.TZDateTime(
      tz.local,
      localDateTime.year,
      localDateTime.month,
      localDateTime.day,
      localDateTime.hour,
      localDateTime.minute,
      localDateTime.second,
    );
  }
}
