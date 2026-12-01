import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/reading_stats.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/pages_per_day_chart.dart';

void main() {
  List<DailyPagesEntry> buildEntries(int count) {
    final start = DateTime(2026, 12, 1).subtract(Duration(days: count - 1));
    return List.generate(count, (i) {
      final pages = i.isEven ? 24 : 8;
      return DailyPagesEntry(
        date: DateTime(start.year, start.month, start.day + i),
        pagesRead: pages,
        goalMet: pages >= 20,
      );
    });
  }

  testWidgets('PagesPerDayChart renders 7-day and 30-day series without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: PagesPerDayChart(
              entries: buildEntries(7),
              dailyGoal: 20,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Goal: 20 pp/day'), findsOneWidget);
    expect(find.text('Dec 1'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: PagesPerDayChart(
              entries: buildEntries(30),
              dailyGoal: 25,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Goal: 25 pp/day'), findsOneWidget);
  });
}
