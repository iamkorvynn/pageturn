import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/log_session_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('LogSessionScreen', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10),
      );
      state = setup.state;
    });

    testWidgets('validates pages read and saves session with clamping/finish', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Animal Farm',
        author: 'George Orwell',
        totalPages: 112,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state, initialBookId: book.id),
        ),
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      expect(find.text('Enter pages read greater than 0'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey<String>('session_pages_field')),
        '150',
      );
      await tester.pump();
      expect(find.textContaining('clamp to 112'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey<String>('session_note_field')),
        'Read in one sitting',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final updated = state.bookById(book.id!)!;
      expect(updated.currentPage, 112);
      expect(updated.status, BookStatus.finished);
      expect(state.sessionsForBook(book.id!), hasLength(1));
    });

    testWidgets('edits an existing session and recomputes book progress', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Siddhartha',
        author: 'Hermann Hesse',
        totalPages: 152,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 160,
      );
      final session = state.sessionsForBook(book.id!).first;

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state, existingSession: session),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey<String>('session_pages_field')),
        '40',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final updated = state.bookById(book.id!)!;
      expect(updated.currentPage, 40);
      expect(updated.status, BookStatus.reading);
    });

    testWidgets('stepper buttons adjust pages read and show streak banner', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Stepper Book',
        author: 'Author',
        totalPages: 200,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state, initialBookId: book.id),
        ),
      );

      expect(find.textContaining('0-day streak'), findsOneWidget);
      await tester.tap(find.byTooltip('Increase pages'));
      await tester.pump();
      expect(find.text('1'), findsOneWidget);

      await tester.tap(find.byTooltip('Increase pages'));
      await tester.pump();
      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.byTooltip('Decrease pages'));
      await tester.pump();
      expect(find.text('1'), findsOneWidget);
    });
  });
}
