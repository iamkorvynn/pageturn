import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/stats_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('StatsScreen dark theme rendering', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 15),
      );
      state = setup.state;
    });

    testWidgets('renders empty StatsScreen in Warm Ink dark theme cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: StatsScreen(appState: state),
        ),
      );
      expect(find.text('Reading Stats'), findsOneWidget);
      expect(find.text('Reading Streaks'), findsOneWidget);
      expect(find.text('Recent Weeks'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders populated streaks, calendar, chart, and cards in dark theme', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Dark Reader',
        author: 'Ada Lovelace',
        totalPages: 240,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 30),
        pagesRead: 25,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 35,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: StatsScreen(appState: state),
        ),
      );

      expect(find.text('2 days'), findsNWidgets(2));
      await tester.scrollUntilVisible(find.text('Most-read author'), 200);
      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.text('60 pages'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders multi-author tie breaking in StatsScreen overview', (
      tester,
    ) async {
      final b1 = await state.addBook(
        title: 'Book Z',
        author: 'Zeta',
        totalPages: 100,
      );
      final b2 = await state.addBook(
        title: 'Book A',
        author: 'Alpha',
        totalPages: 100,
      );
      await state.logSession(
        bookId: b1.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 50,
      );
      await state.logSession(
        bookId: b2.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 50,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.scrollUntilVisible(find.text('Most-read author'), 200);
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('50 pages'), findsOneWidget);
    });

    testWidgets('shows longest streak greater than current streak when broken', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Past Streak',
        author: 'Author',
        totalPages: 300,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 20),
        pagesRead: 20,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 21),
        pagesRead: 20,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 22),
        pagesRead: 20,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 20,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: StatsScreen(appState: state),
        ),
      );
      expect(find.text('1 day'), findsOneWidget);
      expect(find.text('3 days'), findsOneWidget);
    });

    testWidgets('keeps streak alive when yesterday was read and today not yet', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Yesterday Streak',
        author: 'Author',
        totalPages: 200,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 29),
        pagesRead: 15,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 30),
        pagesRead: 25,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: StatsScreen(appState: state),
        ),
      );
      expect(find.text('2 days'), findsNWidgets(2));
      expect(find.text('Not logged today'), findsOneWidget);
    });

    testWidgets('displays 30-day average pages with 1 decimal precision', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Avg Check',
        author: 'Author',
        totalPages: 200,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 15,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.scrollUntilVisible(find.text('Avg pages / day (30d)'), 200);
      expect(find.text('0.5'), findsOneWidget);
    });

    testWidgets('renders 5-week streak calendar header weekdays M..S', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: StatsScreen(appState: state),
        ),
      );
      expect(find.text('M'), findsOneWidget);
      expect(find.text('T'), findsNWidgets(2));
      expect(find.text('W'), findsOneWidget);
      expect(find.text('F'), findsOneWidget);
      expect(find.text('S'), findsNWidgets(2));
    });
  });
}
