import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/daily_goal_dialog.dart';

void main() {
  testWidgets('showDailyGoalDialog validates and returns entered integer', (
    tester,
  ) async {
    int? saved;
    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                saved = await showDailyGoalDialog(
                  context: context,
                  initialGoal: 20,
                );
              },
              child: const Text('Edit Goal'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Edit Goal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    await tester.enterText(find.byType(TextFormField), '0');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter at least 1 page'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '35');
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(saved, 35);
  });
}
