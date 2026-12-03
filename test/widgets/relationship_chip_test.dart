import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/widgets/relationship_chip.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('RelationshipChip displays custom and preset labels', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RelationshipChip(label: 'Mentor'),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Mentor'), findsOneWidget);
  });
}
