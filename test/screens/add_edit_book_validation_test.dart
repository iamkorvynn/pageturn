import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/add_edit_book_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('AddEditBookScreen validation', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState();
      state = setup.state;
    });

    testWidgets('rejects empty title, empty author, and empty total pages', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state),
        ),
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();

      expect(find.text('Please enter a book title'), findsOneWidget);
      expect(find.text('Please enter the author name'), findsOneWidget);
      expect(find.text('Enter total pages greater than 0'), findsOneWidget);
      expect(state.books, isEmpty);
    });

    testWidgets('rejects zero total pages', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state),
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_title_field')),
        'Book',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_author_field')),
        'Author',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_pages_field')),
        '0',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();

      expect(find.text('Enter total pages greater than 0'), findsOneWidget);
      expect(state.books, isEmpty);
    });

    testWidgets('rejects total pages exceeding 50,000', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state),
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_title_field')),
        'Book',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_author_field')),
        'Author',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_pages_field')),
        '50001',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();

      expect(find.text('Enter 50,000 or fewer pages'), findsOneWidget);
      expect(state.books, isEmpty);
    });

    testWidgets('rejects whitespace-only title and author', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state),
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_title_field')),
        '   ',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_author_field')),
        '   ',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_pages_field')),
        '200',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();

      expect(find.text('Please enter a book title'), findsOneWidget);
      expect(find.text('Please enter the author name'), findsOneWidget);
    });

    testWidgets('trims title, author, and notes on valid save', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state),
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_title_field')),
        '  The Dispossessed  ',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_author_field')),
        '  Ursula K. Le Guin  ',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_pages_field')),
        '387',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_notes_field')),
        '  Sci-fi classic  ',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.books, hasLength(1));
      expect(state.books.first.title, 'The Dispossessed');
      expect(state.books.first.author, 'Ursula K. Le Guin');
      expect(state.books.first.totalPages, 387);
      expect(state.books.first.notes, 'Sci-fi classic');
    });
  });
}
