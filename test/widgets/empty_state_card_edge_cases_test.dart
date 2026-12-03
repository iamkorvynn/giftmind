import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/widgets/empty_state_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('EmptyStateCard edge cases', () {
    testWidgets('omits action button when actionLabel or onAction is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateCard(
              icon: Icons.search_off,
              title: 'Empty',
              subtitle: 'Nothing here',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Empty'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });
  });
}
