import 'package:material_ui/material_ui.dart';

import '../screens/gift_mind_shell.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/app_constants.dart';

/// Root Material 3 application widget for GiftMind.
class GiftMindApp extends StatelessWidget {
  const GiftMindApp({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: GiftMindShell(controller: controller),
    );
  }
}
