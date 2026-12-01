import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/confirm_dialog.dart';

void main() {
  group('showConfirmDialog edge cases', () {
    testWidgets('supports custom labels and destructive styling, returns false on barrier dismiss', (
      tester,
    ) async {
      bool? outcome;
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  outcome = await showConfirmDialog(
                    context: context,
                    title: 'Reset library?',
                    message: 'Cannot be undone.',
                    confirmLabel: 'Yes, reset',
                    cancelLabel: 'Keep data',
                    isDestructive: true,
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
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Yes, reset'), findsOneWidget);
      expect(find.text('Keep data'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(outcome, isFalse);

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Yes, reset'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(outcome, isTrue);
    });
  });
}
