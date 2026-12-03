import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SectionHeader edge cases', () {
    testWidgets('renders cleanly without subtitle or trailing action', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SectionHeader(title: 'Upcoming'),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
    });
  });
}
