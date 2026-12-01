import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/library_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/book_query.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('LibraryScreen sorting and book count label', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10),
      );
      state = setup.state;
    });

    testWidgets('shows singular "1 book" when library has one book', (
      tester,
    ) async {
      await state.addBook(
        title: 'Solo Book',
        author: 'Author',
        totalPages: 120,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );
      expect(find.text('1 book'), findsOneWidget);
    });

    testWidgets('updates book count label when status filter narrows results', (
      tester,
    ) async {
      await state.addBook(
        title: 'Zebra',
        author: 'Author 1',
        totalPages: 100,
        status: BookStatus.reading,
      );
      await state.addBook(
        title: 'Alpha',
        author: 'Author 2',
        totalPages: 100,
        status: BookStatus.wantToRead,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );
      expect(find.text('2 books'), findsOneWidget);

      await tester.tap(find.text('Reading').first);
      await tester.pump();
      expect(find.text('Showing 1 of 2 books'), findsOneWidget);
    });

    testWidgets('sorts by Title and Progress via sort menu', (tester) async {
      final a = await state.addBook(
        title: 'Zebra',
        author: 'Author 1',
        totalPages: 100,
        status: BookStatus.reading,
      );
      await state.logSession(
        bookId: a.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 80,
      );
      await state.addBook(
        title: 'Alpha',
        author: 'Author 2',
        totalPages: 100,
        status: BookStatus.wantToRead,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );

      await tester.tap(find.byTooltip('Sort books'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Title'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(state.sortBy, BookSortOption.title);
      expect(state.filteredBooks.first.title, 'Alpha');

      await tester.tap(find.byTooltip('Sort books'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Progress'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(state.sortBy, BookSortOption.progress);
      expect(state.filteredBooks.first.title, 'Zebra');
    });

    testWidgets('renders filtered empty state when status has no books', (
      tester,
    ) async {
      await state.addBook(
        title: 'Only Reading',
        author: 'Author',
        totalPages: 150,
        status: BookStatus.reading,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: LibraryScreen(appState: state),
        ),
      );
      await tester.tap(find.text('Did Not Finish'));
      await tester.pump();
      expect(find.text('No books match your filters'), findsOneWidget);
      expect(find.text('Showing 0 of 1 books'), findsOneWidget);
    });
  });
}
