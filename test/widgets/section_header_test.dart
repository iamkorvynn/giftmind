import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('SectionHeader renders title, subtitle, and action button', (tester) async {
    var clicked = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SectionHeader(
            title: 'Next 7 Days',
            subtitle: '2 celebrations',
            actionLabel: 'See all',
            onAction: () => clicked = true,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Next 7 Days'), findsOneWidget);
    expect(find.text('2 celebrations'), findsOneWidget);
    await tester.tap(find.text('See all'));
    await tester.pump();
    expect(clicked, isTrue);
  });
}
