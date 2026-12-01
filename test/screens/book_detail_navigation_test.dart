import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/book_detail_screen.dart';
import 'package:pageturn/screens/log_session_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('BookDetailScreen navigation', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10),
      );
      state = setup.state;
    });

    testWidgets('tapping Edit book opens AddEditBookScreen', (tester) async {
      final book = await state.addBook(
        title: 'Nav Book',
        author: 'Author',
        totalPages: 200,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );
      await tester.tap(find.byTooltip('Edit book'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Edit Book'), findsOneWidget);
    });

    testWidgets('tapping Log Session opens LogSessionScreen for that book', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Nav Book',
        author: 'Author',
        totalPages: 200,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('detail_log_session_btn')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Log Reading Session'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(LogSessionScreen),
          matching: find.text('Nav Book'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('tapping Edit session opens LogSessionScreen in Edit mode', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Nav Book',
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
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );
      await tester.ensureVisible(find.byTooltip('Edit session'));
      await tester.pump();
      await tester.tap(find.byTooltip('Edit session'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Edit Session'), findsOneWidget);
    });

    testWidgets('logging a session from BookDetailScreen updates progress on return', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Round Trip',
        author: 'Author',
        totalPages: 100,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('detail_log_session_btn')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.enterText(
        find.byKey(const ValueKey<String>('session_pages_field')),
        '35',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('35 / 100 pages'), findsOneWidget);
      expect(find.text('Reading Sessions (1)'), findsOneWidget);
    });
  });
}
