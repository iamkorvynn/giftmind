import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/widgets/empty_state_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('EmptyStateCard renders title, subtitle, and triggers action', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateCard(
            icon: Icons.people_outline,
            title: 'No people yet',
            subtitle: 'Add someone to get started',
            actionLabel: 'Add Person',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('No people yet'), findsOneWidget);
    expect(find.text('Add someone to get started'), findsOneWidget);
    await tester.tap(find.text('Add Person'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
