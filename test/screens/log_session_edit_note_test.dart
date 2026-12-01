import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/log_session_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('LogSessionScreen editing note and validation', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10),
      );
      state = setup.state;
    });

    testWidgets('prefills pages and note when editing an existing session', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 412,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 35,
        note: 'Chapter 2',
      );
      final session = state.sessionsForBook(book.id!).first;

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state, existingSession: session),
        ),
      );
      expect(find.text('Edit Session'), findsOneWidget);
      expect(find.text('Update Session'), findsOneWidget);
      expect(find.text('35'), findsOneWidget);
      expect(find.text('Chapter 2'), findsOneWidget);
    });

    testWidgets('rejects 0 and >50000 pages on edit', (tester) async {
      final book = await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 412,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 35,
      );
      final session = state.sessionsForBook(book.id!).first;

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: LogSessionScreen(appState: state, existingSession: session),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey<String>('session_pages_field')),
        '0',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      expect(find.text('Enter pages read greater than 0'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey<String>('session_pages_field')),
        '60000',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      expect(find.text('Enter 50,000 or fewer pages'), findsOneWidget);
    });

    testWidgets('clears existing note when replaced with whitespace', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 412,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 35,
        note: 'Old note',
      );
      final session = state.sessionsForBook(book.id!).first;

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: LogSessionScreen(appState: state, existingSession: session),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey<String>('session_pages_field')),
        '45',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('session_note_field')),
        '   ',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final edited = state.sessionsForBook(book.id!).first;
      expect(edited.pagesRead, 45);
      expect(edited.note, isNull);
    });

    testWidgets('updates note text and keeps locked book header', (tester) async {
      final book = await state.addBook(
        title: 'Locked Book',
        author: 'Author',
        totalPages: 300,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 20,
      );
      final session = state.sessionsForBook(book.id!).first;

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state, existingSession: session),
        ),
      );

      expect(
        find.byKey(const ValueKey<String>('session_book_dropdown')),
        findsNothing,
      );
      expect(find.text('Locked Book'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey<String>('session_note_field')),
        'Updated thoughts',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.sessionsForBook(book.id!).first.note, 'Updated thoughts');
    });
  });
}
