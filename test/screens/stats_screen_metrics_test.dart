import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/stats_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/stat_summary_card.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('StatsScreen metrics and overview', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 14),
      );
      state = setup.state;
    });

    testWidgets('shows zeroed overview values when no books or sessions exist', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      expect(find.text('0 days'), findsNWidgets(2));
      expect(find.text('Not logged today'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Most-read author'), 200);
      expect(find.text('0'), findsNWidgets(3));
      expect(find.text('0.0'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(2));
    });

    testWidgets('computes all 6 library overview cards from real local data', (
      tester,
    ) async {
      final b1 = await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 100,
      );
      await state.logSession(
        bookId: b1.id!,
        localDate: DateTime(2026, 11, 29),
        pagesRead: 40,
      );
      await state.logSession(
        bookId: b1.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 60,
      );

      final b2 = await state.addBook(
        title: 'Piranesi',
        author: 'Susanna Clarke',
        totalPages: 250,
        status: BookStatus.reading,
      );
      await state.logSession(
        bookId: b2.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 20,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );

      await tester.scrollUntilVisible(find.text('Most-read author'), 200);
      expect(find.text('120'), findsOneWidget); // total pages read
      expect(
        find.descendant(
          of: find.byType(StatSummaryCard),
          matching: find.text('1'),
        ),
        findsNWidgets(2),
      ); // 1 finished, 1 reading
      expect(find.text('4.0'), findsOneWidget); // 120 / 30 days
      expect(find.text('Frank Herbert'), findsOneWidget);
      expect(find.text('100 pages'), findsOneWidget);
    });

    testWidgets('updates StatsScreen reactively when new session is logged', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Live Stats',
        author: 'Author X',
        totalPages: 200,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      expect(find.text('Not logged today'), findsOneWidget);

      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 30,
      );
      await tester.pump();
      expect(find.text('Logged today'), findsOneWidget);
      expect(find.text('1 day'), findsNWidgets(2));
    });

    testWidgets('updates goal day count header when daily goal changes', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Goal Book',
        author: 'Author',
        totalPages: 200,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 25,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.textContaining('Daily Log (Last 7 days'));
      expect(find.text('Daily Log (Last 7 days • 1/7 goal days)'), findsOneWidget);

      await state.updateDailyPageGoal(40);
      await tester.pump();
      expect(find.text('Daily Log (Last 7 days • 0/7 goal days)'), findsOneWidget);
    });

    testWidgets('recalculates averageDaysToFinish across multiple finished books', (
      tester,
    ) async {
      final b1 = await state.addBook(
        title: 'Book One',
        author: 'Author A',
        totalPages: 100,
      );
      await state.logSession(
        bookId: b1.id!,
        localDate: DateTime(2026, 11, 21),
        pagesRead: 40,
      );
      await state.logSession(
        bookId: b1.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 60,
      );
      final b2 = await state.addBook(
        title: 'Book Two',
        author: 'Author B',
        totalPages: 50,
      );
      await state.logSession(
        bookId: b2.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 50,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.scrollUntilVisible(find.text('Avg days to finish'), 200);
      expect(find.text('5.0 d'), findsOneWidget);
    });

    testWidgets('excludes Did Not Finish books from currently reading and finished counts', (
      tester,
    ) async {
      await state.addBook(
        title: 'Paused',
        author: 'Author P',
        totalPages: 300,
        status: BookStatus.didNotFinish,
      );
      await state.addBook(
        title: 'Wishlist',
        author: 'Author W',
        totalPages: 220,
        status: BookStatus.wantToRead,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.scrollUntilVisible(find.text('Currently reading'), 200);
      expect(
        find.descendant(
          of: find.byType(StatSummaryCard),
          matching: find.text('0'),
        ),
        findsNWidgets(3),
      );
    });

    testWidgets('updates StatsScreen when session and book are deleted', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Temp Stats',
        author: 'Author T',
        totalPages: 100,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 45,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      expect(find.text('Logged today'), findsOneWidget);

      await state.deleteSession(state.sessions.first.id!);
      await state.deleteBook(book.id!);
      await tester.pump();
      expect(find.text('Not logged today'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Most-read author'), 200);
      expect(find.text('—'), findsNWidgets(2));
    });

    testWidgets('aggregates multiple sessions on same day in Daily Log', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Split Sessions',
        author: 'Author S',
        totalPages: 200,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 12,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 18,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.text('30 pp'));
      expect(find.text('30 pp'), findsOneWidget);
    });
  });
}
