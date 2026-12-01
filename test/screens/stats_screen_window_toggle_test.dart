import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/stats_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('StatsScreen 7d and 30d window toggle', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 14),
      );
      state = setup.state;
    });

    testWidgets('defaults to 7-day window and displays 7d goal line label', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.text('Pages per Day'));
      expect(find.text('Daily Log (Last 7 days • 0/7 goal days)'), findsOneWidget);
      expect(find.text('Goal: 20 pp/day'), findsOneWidget);
    });

    testWidgets('switching 7d -> 30d -> 7d updates header and visible rows', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Window Book',
        author: 'Author',
        totalPages: 300,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 15),
        pagesRead: 42,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 28,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.text('30d'));
      await tester.pump();
      expect(find.text('42 pp'), findsNothing);
      expect(find.text('28 pp'), findsOneWidget);

      await tester.tap(find.text('30d'));
      await tester.pump();
      expect(find.text('Daily Log (Last 30 days • 2/30 goal days)'), findsOneWidget);
      await tester.ensureVisible(find.text('42 pp'));
      expect(find.text('42 pp'), findsOneWidget);

      await tester.ensureVisible(find.text('7d'));
      await tester.pump();
      await tester.tap(find.text('7d'));
      await tester.pump();
      expect(find.text('Daily Log (Last 7 days • 1/7 goal days)'), findsOneWidget);
      expect(find.text('42 pp'), findsNothing);
    });

    testWidgets('shows empty notice in 30d mode when no sessions exist in 30 days', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Old Book',
        author: 'Author',
        totalPages: 200,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 10, 1),
        pagesRead: 50,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.text('30d'));
      await tester.pump();
      await tester.tap(find.text('30d'));
      await tester.pump();

      expect(find.text('No pages logged in this period.'), findsOneWidget);
    });

    testWidgets('displays custom daily goal in PagesPerDayChart footer', (
      tester,
    ) async {
      await state.updateDailyPageGoal(45);
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.text('Goal: 45 pp/day'));
      expect(find.text('Goal: 45 pp/day'), findsOneWidget);
    });

    testWidgets('counts multiple goal-met days in 30d window header', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Consistent',
        author: 'Author',
        totalPages: 400,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 10),
        pagesRead: 25,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 11),
        pagesRead: 10,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 20,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.text('30d'));
      await tester.pump();
      await tester.tap(find.text('30d'));
      await tester.pump();

      expect(find.text('Daily Log (Last 30 days • 2/30 goal days)'), findsOneWidget);
    });

    testWidgets('orders Daily Log rows newest first when switching to 30d', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Ordered',
        author: 'Author',
        totalPages: 300,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 12),
        pagesRead: 14,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 22,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.text('30d'));
      await tester.pump();
      await tester.tap(find.text('30d'));
      await tester.pump();

      await tester.ensureVisible(find.text('14 pp'));
      final yTop = tester.getTopLeft(find.text('22 pp')).dy;
      final yBottom = tester.getTopLeft(find.text('14 pp')).dy;
      expect(yTop, lessThan(yBottom));
    });

    testWidgets('shows zeroed 30d goal days when all days fall short of goal', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Short Sessions',
        author: 'Author',
        totalPages: 200,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 20),
        pagesRead: 5,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.text('30d'));
      await tester.pump();
      await tester.tap(find.text('30d'));
      await tester.pump();
      expect(find.text('Daily Log (Last 30 days • 0/30 goal days)'), findsOneWidget);
    });

    testWidgets('toggling 30d updates chart date range start label', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.text('Nov 25'));
      expect(find.text('Nov 25'), findsOneWidget);

      await tester.ensureVisible(find.text('30d'));
      await tester.pump();
      await tester.tap(find.text('30d'));
      await tester.pump();
      await tester.ensureVisible(find.text('Nov 2'));
      expect(find.text('Nov 2'), findsOneWidget);
    });

    testWidgets('preserves 30d selection when new session is logged', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Keep Window',
        author: 'Author',
        totalPages: 200,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.text('30d'));
      await tester.pump();
      await tester.tap(find.text('30d'));
      await tester.pump();

      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 25,
      );
      await tester.pump();
      expect(find.text('Daily Log (Last 30 days • 1/30 goal days)'), findsOneWidget);
    });
  });
}
