import 'package:timezone/timezone.dart' as tz;

/// Platform-agnostic abstraction over local notification scheduling.
abstract class NotificationClient {
  Future<void> initialize();

  Future<bool> requestPermissions();

  Future<void> zonedSchedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    String? payload,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();
}

/// No-op notification client useful in headless environments or tests.
class NoopNotificationClient implements NotificationClient {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> zonedSchedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    String? payload,
  }) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}
}
