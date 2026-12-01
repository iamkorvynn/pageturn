import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/book_detail_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/status_badge.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('BookDetailScreen quick status menu', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10),
      );
      state = setup.state;
    });

    testWidgets('changes status from Want to Read to Reading and Did Not Finish', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Status Switcher',
        author: 'Author',
        totalPages: 250,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(StatusBadge),
          matching: find.text('Want to Read'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Change reading status'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Reading').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(state.bookById(book.id!)!.status, BookStatus.reading);
      expect(
        find.descendant(
          of: find.byType(StatusBadge),
          matching: find.text('Reading'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Change reading status'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Did Not Finish').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(state.bookById(book.id!)!.status, BookStatus.didNotFinish);
    });

    testWidgets('cancelling delete book dialog preserves the book', (tester) async {
      final book = await state.addBook(
        title: 'Keep Me',
        author: 'Author',
        totalPages: 120,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );

      await tester.tap(find.byTooltip('Delete book'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(state.books, hasLength(1));
      expect(find.text('Keep Me'), findsOneWidget);
    });

    testWidgets('cancelling delete session dialog preserves session and pages', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Keep Session',
        author: 'Author',
        totalPages: 120,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );

      await tester.ensureVisible(find.byTooltip('Delete session'));
      await tester.pump();
      await tester.tap(find.byTooltip('Delete session'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(state.bookById(book.id!)!.currentPage, 30);
      expect(state.sessionsForBook(book.id!), hasLength(1));
    });
  });
}
