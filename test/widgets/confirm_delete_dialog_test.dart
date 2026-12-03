import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/widgets/confirm_delete_dialog.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('showConfirmDeleteDialog returns true on confirm and false on cancel', (tester) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await showConfirmDeleteDialog(
                  context,
                  title: 'Delete Person',
                  message: 'Are you sure?',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Delete Person'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(result, isFalse);

    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(result, isTrue);
  });
}
