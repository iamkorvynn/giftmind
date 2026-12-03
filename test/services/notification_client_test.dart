import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/services/notification_client.dart';
import 'package:giftmind/services/timezone_service.dart';

void main() {
  group('NoopNotificationClient', () {
    final client = NoopNotificationClient();

    test('initialize completes cleanly', () async {
      await client.initialize();
    });

    test('requestPermissions returns true', () async {
      expect(await client.requestPermissions(), isTrue);
    });

    test('zonedSchedule completes cleanly', () async {
      await client.zonedSchedule(
        id: 1,
        title: 'Test',
        body: 'Body',
        scheduledDate: TimezoneService.toLocalTz(DateTime(2027, 1, 1, 9, 0)),
        payload: 'occasion:1',
      );
    });

    test('cancel and cancelAll complete cleanly', () async {
      await client.cancel(1);
      await client.cancelAll();
    });
  });
}
