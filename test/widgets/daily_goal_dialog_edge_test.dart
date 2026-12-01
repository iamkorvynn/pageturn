import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/daily_goal_dialog.dart';

void main() {
  group('showDailyGoalDialog validation and cancel', () {
    testWidgets('validates 0 and >10000 and returns null on cancel', (tester) async {
      int? result = -1;
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await showDailyGoalDialog(
                    context: context,
                    initialGoal: 20,
                  );
                },
                child: const Text('Goal'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Goal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.enterText(find.byType(TextFormField), '0');
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Enter at least 1 page'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '10001');
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Enter 10,000 or fewer pages'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(result, isNull);
    });
  });
}
