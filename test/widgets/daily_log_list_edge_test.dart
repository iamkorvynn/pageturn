import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/reading_stats.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/daily_log_list.dart';

void main() {
  group('DailyLogList edge cases', () {
    final entries = [
      DailyPagesEntry(
        date: DateTime(2026, 11, 29),
        pagesRead: 0,
        goalMet: false,
      ),
      DailyPagesEntry(
        date: DateTime(2026, 11, 30),
        pagesRead: 15,
        goalMet: false,
      ),
      DailyPagesEntry(
        date: DateTime(2026, 12, 1),
        pagesRead: 25,
        goalMet: true,
      ),
    ];

    testWidgets('showEmptyDays=false hides zero-page rows and shows goal icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: Scaffold(body: DailyLogList(entries: entries)),
        ),
      );
      expect(find.text('0 pp'), findsNothing);
      expect(find.text('15 pp'), findsOneWidget);
      expect(find.text('25 pp'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('showEmptyDays=true displays zero-page days in dark theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: Scaffold(
            body: DailyLogList(entries: entries, showEmptyDays: true),
          ),
        ),
      );
      expect(find.text('0 pp'), findsOneWidget);
      expect(find.text('15 pp'), findsOneWidget);
      expect(find.text('25 pp'), findsOneWidget);
    });
  });
}
