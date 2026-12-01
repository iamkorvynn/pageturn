import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/app.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/cover_palette.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('End-to-end reading tracker UI flow', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 14),
      );
      state = setup.state;
    });

    testWidgets('starts empty, adds book via UI, logs sessions to finish, and verifies Stats', (
      tester,
    ) async {
      await tester.pumpWidget(PageTurnApp(appState: state));
      expect(find.text('Your shelf is empty'), findsOneWidget);

      // 1. Add a book through AddEditBookScreen
      await tester.tap(find.byKey(const ValueKey<String>('add_book_fab')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.enterText(
        find.byKey(const ValueKey<String>('book_title_field')),
        'The Lathe of Heaven',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_author_field')),
        'Ursula K. Le Guin',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_pages_field')),
        '184',
      );
      final swatch = CoverPalette.swatches.first;
      await tester.ensureVisible(
        find.byKey(ValueKey<String>('cover_color_${swatch.value}')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(ValueKey<String>('cover_color_${swatch.value}')),
      );
      await tester.pump();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();

      expect(find.text('The Lathe of Heaven'), findsOneWidget);
      expect(find.text('0 / 184 pages'), findsOneWidget);

      // 2. Open BookDetailScreen and log partial session
      await tester.tap(find.text('The Lathe of Heaven'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(
        find.byKey(const ValueKey<String>('detail_log_session_btn')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      await tester.enterText(
        find.byKey(const ValueKey<String>('session_pages_field')),
        '84',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('84 / 184 pages'), findsOneWidget);
      expect(find.text('100 pp remaining'), findsOneWidget);

      // 3. Log remaining pages using Finish chip
      await tester.tap(
        find.byKey(const ValueKey<String>('detail_log_session_btn')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Finish (100 pp)'));
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('184 / 184 pages'), findsOneWidget);
      expect(state.books.first.status, BookStatus.finished);

      // 4. Pop back to Library and verify Goal reached today + Stats tab
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Goal reached today!'), findsOneWidget);
      expect(find.text('184 / 20 pages logged'), findsOneWidget);

      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.text('Logged today'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Most-read author'), 200);
      expect(find.text('Ursula K. Le Guin'), findsOneWidget);
      expect(find.text('184 pages'), findsOneWidget);
    });

    testWidgets('editing and deleting sessions from BookDetailScreen updates Stats live', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Editable Flow',
        author: 'Author E',
        totalPages: 100,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 100,
      );

      await tester.pumpWidget(PageTurnApp(appState: state));
      expect(find.text('Goal reached today!'), findsOneWidget);

      await tester.tap(find.text('Editable Flow'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.ensureVisible(find.byTooltip('Delete session'));
      await tester.pump();
      await tester.tap(find.byTooltip('Delete session'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.bookById(book.id!)!.currentPage, 0);
      expect(state.bookById(book.id!)!.status, BookStatus.wantToRead);

      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text("Today's Reading"), findsOneWidget);
      expect(find.text('0 / 20 pages (20 to go)'), findsOneWidget);
    });

    testWidgets('editing a book from BookDetailScreen updates Library card immediately', (
      tester,
    ) async {
      await state.addBook(
        title: 'Old Title',
        author: 'Old Author',
        totalPages: 150,
      );

      await tester.pumpWidget(PageTurnApp(appState: state));
      await tester.tap(find.text('Old Title'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      await tester.tap(find.byTooltip('Edit book'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      await tester.enterText(
        find.byKey(const ValueKey<String>('book_title_field')),
        'Revised Title',
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('book_notes_field')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Revised Title'), findsOneWidget);
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Revised Title'), findsOneWidget);
      expect(find.text('Old Title'), findsNothing);
    });

    testWidgets('deleting a book from BookDetailScreen returns to empty Library state', (
      tester,
    ) async {
      await state.addBook(
        title: 'Disposable',
        author: 'Author D',
        totalPages: 90,
      );
      await tester.pumpWidget(PageTurnApp(appState: state));
      await tester.tap(find.text('Disposable'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      await tester.tap(find.byTooltip('Delete book'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Your shelf is empty'), findsOneWidget);
    });
  });
}
