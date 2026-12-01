import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/streak_info.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/streak_summary_card.dart';

void main() {
  testWidgets('StreakSummaryCard displays current, longest, and today badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: const Scaffold(
          body: StreakSummaryCard(
            streak: StreakInfo(
              currentStreak: 1,
              longestStreak: 7,
              readToday: true,
              calendarDays: [],
            ),
          ),
        ),
      ),
    );

    expect(find.text('1 day'), findsOneWidget);
    expect(find.text('7 days'), findsOneWidget);
    expect(find.text('Logged today'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: const Scaffold(
          body: StreakSummaryCard(streak: StreakInfo.empty),
        ),
      ),
    );

    expect(find.text('0 days'), findsNWidgets(2));
    expect(find.text('Not logged today'), findsOneWidget);
  });
}
