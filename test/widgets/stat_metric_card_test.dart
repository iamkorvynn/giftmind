import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/widgets/stat_metric_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('StatMetricCard renders metric value, label, and subtitle', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatMetricCard(
            icon: Icons.card_giftcard,
            label: 'Gifts Given',
            value: '12',
            subtitle: 'This year',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('12'), findsOneWidget);
    expect(find.text('Gifts Given'), findsOneWidget);
    expect(find.text('This year'), findsOneWidget);
  });
}
