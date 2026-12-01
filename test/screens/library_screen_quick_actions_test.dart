import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/library_screen.dart';
import 'package:pageturn/screens/log_session_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('LibraryScreen quick navigation actions', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10),
      );
      state = setup.state;
    });

    testWidgets('tapping Log pages on DailyGoalBanner opens LogSessionScreen', (
      tester,
    ) async {
      await state.addBook(
        title: 'Quick Nav Book',
        author: 'Author',
        totalPages: 200,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );
      await tester.tap(find.text('Log pages'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Log Reading Session'), findsOneWidget);
    });

    testWidgets('tapping quick-log icon on BookListTile opens LogSessionScreen', (
      tester,
    ) async {
      await state.addBook(
        title: 'Quick Nav Book',
        author: 'Author',
        totalPages: 200,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );
      await tester.ensureVisible(find.byTooltip('Log reading session'));
      await tester.pump();
      await tester.tap(find.byTooltip('Log reading session'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Log Reading Session'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(LogSessionScreen),
          matching: find.text('Quick Nav Book'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('tapping a book card opens BookDetailScreen', (tester) async {
      await state.addBook(
        title: 'Quick Nav Book',
        author: 'Author',
        totalPages: 200,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );
      await tester.tap(find.text('Quick Nav Book'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Book Details'), findsOneWidget);
    });

    testWidgets('logging session updates Goal reached today state on banner', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Banner Update Book',
        author: 'Author',
        totalPages: 200,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );
      expect(find.text("Today's Reading"), findsOneWidget);

      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 25,
      );
      await tester.pump();

      expect(find.text('Goal reached today!'), findsOneWidget);
      expect(find.text('25 / 20 pages logged'), findsOneWidget);
      expect(find.text('1 d streak'), findsOneWidget);
    });
  });
}
