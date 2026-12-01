import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/add_edit_book_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('AddEditBookScreen', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState();
      state = setup.state;
    });

    testWidgets('validates required fields even when scrolled down', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state),
        ),
      );

      final saveBtn = find.byKey(const ValueKey<String>('save_book_button'));
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();

      expect(find.text('Please enter a book title'), findsOneWidget);
      expect(find.text('Please enter the author name'), findsOneWidget);
      expect(find.text('Enter total pages greater than 0'), findsOneWidget);
      expect(state.books, isEmpty);
    });

    testWidgets('adds a new book with status, rating, and notes', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey<String>('book_title_field')),
        'The Dispossessed',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_author_field')),
        'Ursula K. Le Guin',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_pages_field')),
        '387',
      );
      await tester.tap(find.text('Reading'));
      await tester.pump();

      final star5 = find.byKey(const ValueKey<String>('rating_star_5'));
      await tester.ensureVisible(star5);
      await tester.pump();
      await tester.tap(star5);
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey<String>('book_notes_field')),
        'Anarchist classic',
      );

      final saveBtn = find.byKey(const ValueKey<String>('save_book_button'));
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(state.books, hasLength(1));
      final created = state.books.first;
      expect(created.title, 'The Dispossessed');
      expect(created.author, 'Ursula K. Le Guin');
      expect(created.totalPages, 387);
      expect(created.status, BookStatus.reading);
      expect(created.rating, 5);
      expect(created.notes, 'Anarchist classic');
    });

    testWidgets('edits an existing book and persists updates', (tester) async {
      final created = await state.addBook(
        title: 'The Dispossessed',
        author: 'Ursula K. Le Guin',
        totalPages: 387,
        status: BookStatus.reading,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state, existingBook: created),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey<String>('book_pages_field')),
        '400',
      );
      final saveBtn = find.byKey(const ValueKey<String>('save_book_button'));
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(state.books.first.totalPages, 400);
    });
  });
}
