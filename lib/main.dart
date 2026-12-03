import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/flutter_local_notifications_client.dart';
import 'services/gift_mind_repository.dart';
import 'services/timezone_service.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  TimezoneService.ensureInitialized();

  final notificationClient = FlutterLocalNotificationsClient();
  await notificationClient.initialize();

  final repository = GiftMindRepository.create(
    notificationClient: notificationClient,
  );
  final controller = AppController(repository: repository);
  await controller.initialize();
  await repository.syncReminders();

  runApp(GiftMindApp(controller: controller));
}
