import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/log_session_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('LogSessionScreen default book selection and dropdown', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10),
      );
      state = setup.state;
    });

    testWidgets('defaults dropdown to active Reading book instead of Want to Read', (
      tester,
    ) async {
      await state.addBook(
        title: 'Want Book',
        author: 'Author 1',
        totalPages: 200,
        status: BookStatus.wantToRead,
      );
      final reading = await state.addBook(
        title: 'Active Book',
        author: 'Author 2',
        totalPages: 300,
        status: BookStatus.reading,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey<String>('session_pages_field')),
        '25',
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

      expect(state.bookById(reading.id!)!.currentPage, 25);
    });

    testWidgets('falls back to first book when no book has Reading status', (
      tester,
    ) async {
      final first = await state.addBook(
        title: 'First Want Book',
        author: 'Author 1',
        totalPages: 180,
        status: BookStatus.wantToRead,
      );
      await state.addBook(
        title: 'Second Finished Book',
        author: 'Author 2',
        totalPages: 200,
        status: BookStatus.finished,
      );

      final expectedBookId = state.books.first.id!;
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state),
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('session_pages_field')),
        '15',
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

      expect(state.bookById(expectedBookId)!.currentPage, 15);
      expect(first.id, isNot(expectedBookId));
    });

    testWidgets('allows switching book in dropdown before logging', (tester) async {
      final b1 = await state.addBook(
        title: 'Book One',
        author: 'A',
        totalPages: 100,
        status: BookStatus.reading,
      );
      final b2 = await state.addBook(
        title: 'Book Two',
        author: 'B',
        totalPages: 150,
        status: BookStatus.wantToRead,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state),
        ),
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('session_book_dropdown')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Book Two (0/150)').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.enterText(
        find.byKey(const ValueKey<String>('session_pages_field')),
        '30',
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

      expect(state.bookById(b1.id!)!.currentPage, 0);
      expect(state.bookById(b2.id!)!.currentPage, 30);
    });

    testWidgets('opens date picker when tapping session date button', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Dated Book',
        author: 'Author',
        totalPages: 200,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state, initialBookId: book.id),
        ),
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('session_date_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
    });
  });
}
