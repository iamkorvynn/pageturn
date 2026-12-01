import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/reading_stats.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/daily_log_list.dart';

void main() {
  testWidgets('DailyLogList shows empty notice or newest-first rows', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: Scaffold(
          body: DailyLogList(
            entries: [
              DailyPagesEntry(
                date: DateTime(2026, 11, 30),
                pagesRead: 0,
                goalMet: false,
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('No pages logged in this period.'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: Scaffold(
          body: DailyLogList(
            entries: [
              DailyPagesEntry(
                date: DateTime(2026, 11, 30),
                pagesRead: 12,
                goalMet: false,
              ),
              DailyPagesEntry(
                date: DateTime(2026, 12, 1),
                pagesRead: 25,
                goalMet: true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('25 pp'), findsOneWidget);
    expect(find.text('12 pp'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });
}
