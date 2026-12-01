import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/add_edit_book_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/cover_palette.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('AddEditBookScreen editing and clearing', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState();
      state = setup.state;
    });

    testWidgets('prefills all existing book fields in edit mode', (tester) async {
      final book = await state.addBook(
        title: 'Piranesi',
        author: 'Susanna Clarke',
        totalPages: 272,
        status: BookStatus.reading,
        coverColor: CoverPalette.swatches.first.value,
        rating: 5,
        notes: 'Initial note',
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state, existingBook: book),
        ),
      );
      expect(find.text('Edit Book'), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);
      expect(find.text('Piranesi'), findsOneWidget);
      expect(find.text('Susanna Clarke'), findsOneWidget);
      expect(find.text('272'), findsOneWidget);
      expect(find.text('Initial note'), findsOneWidget);
    });

    testWidgets('clears optional coverColor, rating, and notes when editing', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Piranesi',
        author: 'Susanna Clarke',
        totalPages: 272,
        status: BookStatus.reading,
        coverColor: CoverPalette.swatches.first.value,
        rating: 5,
        notes: 'Initial note',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: AddEditBookScreen(appState: state, existingBook: book),
        ),
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('cover_color_none')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('cover_color_none')));
      await tester.pump();

      await tester.ensureVisible(find.text('Clear'));
      await tester.pump();
      await tester.tap(find.text('Clear'));
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey<String>('book_notes_field')),
        '',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final updated = state.bookById(book.id!)!;
      expect(updated.coverColor, isNull);
      expect(updated.rating, isNull);
      expect(updated.notes, isNull);
    });

    testWidgets('shrinking totalPages below currentPage clamps and marks Finished', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Long Book',
        author: 'Author',
        totalPages: 300,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 150,
      );
      final current = state.bookById(book.id!)!;

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state, existingBook: current),
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_pages_field')),
        '120',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final updated = state.bookById(book.id!)!;
      expect(updated.totalPages, 120);
      expect(updated.currentPage, 120);
      expect(updated.status, BookStatus.finished);
    });

    testWidgets('updating status to Want to Read clears finishedAt', (tester) async {
      final book = await state.addBook(
        title: 'Done Book',
        author: 'Author',
        totalPages: 100,
        status: BookStatus.finished,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state, existingBook: book),
        ),
      );
      await tester.ensureVisible(find.text('Want to Read'));
      await tester.pump();
      await tester.tap(find.text('Want to Read'));
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final updated = state.bookById(book.id!)!;
      expect(updated.status, BookStatus.wantToRead);
      expect(updated.finishedAt, isNull);
    });
  });
}
