import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/streak_info.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/streak_summary_card.dart';

void main() {
  group('StreakSummaryCard edge cases', () {
    testWidgets('uses singular "day" for 1-day streaks and Not logged today badge', (
      tester,
    ) async {
      const info = StreakInfo(
        currentStreak: 1,
        longestStreak: 1,
        readToday: false,
        calendarDays: <CalendarDayEntry>[],
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: const Scaffold(body: StreakSummaryCard(streak: info)),
        ),
      );
      expect(find.text('1 day'), findsNWidgets(2));
      expect(find.text('Not logged today'), findsOneWidget);
    });

    testWidgets('uses plural "days" and Logged today badge in dark theme', (
      tester,
    ) async {
      const info = StreakInfo(
        currentStreak: 0,
        longestStreak: 14,
        readToday: true,
        calendarDays: <CalendarDayEntry>[],
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: const Scaffold(body: StreakSummaryCard(streak: info)),
        ),
      );
      expect(find.text('0 days'), findsOneWidget);
      expect(find.text('14 days'), findsOneWidget);
      expect(find.text('Logged today'), findsOneWidget);
    });
  });
}
