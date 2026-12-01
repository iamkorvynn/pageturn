import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/streak_calculator.dart';
import 'package:pageturn/widgets/streak_calendar_grid.dart';

void main() {
  testWidgets('StreakCalendarGrid renders 5 weeks, headers, and legend', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 1, 12);
    final days = StreakCalculator.buildCalendarDays(
      {
        DateTime(2026, 11, 30): 12,
        DateTime(2026, 12, 1): 25,
      },
      weeks: 5,
      dailyGoal: 20,
      now: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: StreakCalendarGrid(days: days),
          ),
        ),
      ),
    );

    expect(find.text('Recent Weeks'), findsOneWidget);
    expect(find.text('Goal met'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Missed'), findsOneWidget);
    expect(find.byTooltip('Dec 1: 25 pages'), findsOneWidget);
    expect(find.byTooltip('Nov 30: 12 pages'), findsOneWidget);
  });
}
