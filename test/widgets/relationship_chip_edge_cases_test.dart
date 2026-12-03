import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/widgets/relationship_chip.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('RelationshipChip edge cases', () {
    const labels = ['Family', 'Friend', 'Partner', 'Colleague', 'Book Club Mentor'];
    for (final label in labels) {
      testWidgets('renders "$label" label cleanly', (tester) async {
        await tester.pumpWidget(
          MaterialApp(home: Scaffold(body: RelationshipChip(label: label))),
        );
        await tester.pump();
        expect(find.text(label), findsOneWidget);
      });
    }
  });
}
