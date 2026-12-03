import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/theme/app_colors.dart';
import 'package:giftmind/widgets/stat_metric_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('StatMetricCard edge cases', () {
    testWidgets('renders without subtitle and applies custom accentColor', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatMetricCard(
              icon: Icons.people,
              label: 'People',
              value: '7',
              accentColor: AppColors.secondary,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('7'), findsOneWidget);
      expect(find.text('People'), findsOneWidget);
      final icon = tester.widget<Icon>(find.byIcon(Icons.people));
      expect(icon.color, AppColors.secondary);
    });
  });
}
