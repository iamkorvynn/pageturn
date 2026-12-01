import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/reading_stats.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/pages_per_day_chart.dart';

void main() {
  group('PagesPerDayChart edge cases', () {
    testWidgets('handles empty entries list without throwing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: const Scaffold(
            body: PagesPerDayChart(entries: [], dailyGoal: 20),
          ),
        ),
      );
      expect(find.byType(PagesPerDayChart), findsOneWidget);
      expect(find.text('Goal: 20 pp/day'), findsNothing);
    });

    testWidgets('renders all-zero and goal-exceeding entries in dark theme', (
      tester,
    ) async {
      final entries = [
        DailyPagesEntry(
          date: DateTime(2026, 11, 30),
          pagesRead: 0,
          goalMet: false,
        ),
        DailyPagesEntry(
          date: DateTime(2026, 12, 1),
          pagesRead: 120,
          goalMet: true,
        ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: Scaffold(
            body: PagesPerDayChart(entries: entries, dailyGoal: 0),
          ),
        ),
      );
      expect(find.text('Goal: 1 pp/day'), findsOneWidget);
      expect(find.text('Nov 30'), findsOneWidget);
      expect(find.text('Dec 1'), findsOneWidget);
    });
  });
}
