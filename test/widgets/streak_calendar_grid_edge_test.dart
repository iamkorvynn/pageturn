import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/streak_info.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/streak_calendar_grid.dart';

void main() {
  group('StreakCalendarGrid edge cases', () {
    testWidgets('renders cleanly with empty days list', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: const Scaffold(body: StreakCalendarGrid(days: [])),
        ),
      );
      expect(find.text('Recent Weeks'), findsOneWidget);
      expect(find.text('Goal met'), findsOneWidget);
      expect(find.text('Read'), findsOneWidget);
      expect(find.text('Missed'), findsOneWidget);
    });

    testWidgets('renders goalMet, read, missed, today, and future semantics in dark theme', (
      tester,
    ) async {
      final days = [
        CalendarDayEntry(
          date: DateTime(2026, 11, 30),
          pagesRead: 25,
          hasSession: true,
          goalMet: true,
          isToday: false,
          isFuture: false,
        ),
        CalendarDayEntry(
          date: DateTime(2026, 12, 1),
          pagesRead: 10,
          hasSession: true,
          goalMet: false,
          isToday: true,
          isFuture: false,
        ),
        CalendarDayEntry(
          date: DateTime(2026, 12, 2),
          pagesRead: 0,
          hasSession: false,
          goalMet: false,
          isToday: false,
          isFuture: false,
        ),
        CalendarDayEntry(
          date: DateTime(2026, 12, 3),
          pagesRead: 0,
          hasSession: false,
          goalMet: false,
          isToday: false,
          isFuture: true,
        ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: Scaffold(body: StreakCalendarGrid(days: days)),
        ),
      );
      expect(find.byTooltip('Nov 30: 25 pages'), findsOneWidget);
      expect(find.byTooltip('Dec 1: 10 pages'), findsOneWidget);
      expect(find.byTooltip('Dec 2: 0 pages'), findsOneWidget);
      expect(find.byTooltip('Dec 3'), findsOneWidget);
    });
  });
}
