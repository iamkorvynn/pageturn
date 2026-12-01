import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/library_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/book_query.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('LibraryScreen search controller sync', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState();
      state = setup.state;
    });

    testWidgets('clears TextField when AppState.clearAllData resets searchQuery', (
      tester,
    ) async {
      await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 412,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );

      await tester.enterText(find.byType(TextField), 'dune');
      await tester.pump();
      expect(state.searchQuery, 'dune');

      await state.clearAllData();
      await state.addBook(
        title: 'Foundation',
        author: 'Isaac Asimov',
        totalPages: 255,
      );
      await tester.pump();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, isEmpty);
      expect(find.text('Foundation'), findsOneWidget);
    });

    testWidgets('preserves active search and status filter across rebuilds', (
      tester,
    ) async {
      await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 412,
        status: BookStatus.reading,
      );
      await state.addBook(
        title: 'Dune Messiah',
        author: 'Frank Herbert',
        totalPages: 256,
        status: BookStatus.wantToRead,
      );

      state.setSearchQuery('dune');
      state.setStatusFilter(BookStatus.reading);
      state.setSortBy(BookSortOption.title);

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );

      expect(find.text('Dune'), findsOneWidget);
      expect(find.text('Dune Messiah'), findsNothing);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, 'dune');
    });

    testWidgets('Clear Filters resets search, status filter, and sort order', (
      tester,
    ) async {
      await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 412,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );

      state.setSortBy(BookSortOption.progress);
      await tester.enterText(find.byType(TextField), 'unknown');
      await tester.pump();
      expect(find.text('No books match your filters'), findsOneWidget);

      await tester.tap(find.text('Clear Filters'));
      await tester.pump();
      expect(state.searchQuery, isEmpty);
      expect(state.statusFilter, isNull);
      expect(state.sortBy, BookSortOption.recentlyUpdated);
      expect(find.text('Dune'), findsOneWidget);
    });
  });
}
