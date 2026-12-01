import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/log_session_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('LogSessionScreen quick page presets', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10),
      );
      state = setup.state;
    });

    testWidgets('shows +10, +20, +30 and Finish chips for unfinished book', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Preset Book',
        author: 'Author',
        totalPages: 50,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state, initialBookId: book.id),
        ),
      );
      expect(find.text('+10 pp'), findsOneWidget);
      expect(find.text('+20 pp'), findsOneWidget);
      expect(find.text('+30 pp'), findsOneWidget);
      expect(find.text('Finish (50 pp)'), findsOneWidget);
    });

    testWidgets('tapping +10 and +30 updates pages text field', (tester) async {
      final book = await state.addBook(
        title: 'Preset Book',
        author: 'Author',
        totalPages: 120,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state, initialBookId: book.id),
        ),
      );

      await tester.tap(find.text('+10 pp'));
      await tester.pump();
      expect(find.text('10'), findsOneWidget);

      await tester.tap(find.text('+30 pp'));
      await tester.pump();
      expect(find.text('30'), findsOneWidget);
    });

    testWidgets('Finish chip completes book and shows exact finish hint', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Short Book',
        author: 'Author',
        totalPages: 50,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state, initialBookId: book.id),
        ),
      );

      await tester.tap(find.text('Finish (50 pp)'));
      await tester.pump();
      expect(find.textContaining('marked Finished!'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('save_session_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.bookById(book.id!)!.currentPage, 50);
      expect(state.bookById(book.id!)!.status, BookStatus.finished);
    });

    testWidgets('hides Finish chip when remainingPages is 0', (tester) async {
      final book = await state.addBook(
        title: 'Already Done',
        author: 'Author',
        totalPages: 40,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 40,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state, initialBookId: book.id),
        ),
      );
      expect(find.textContaining('Finish ('), findsNothing);
    });
  });
}
