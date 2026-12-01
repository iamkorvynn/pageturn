import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/book_detail_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('BookDetailScreen missing book, dates, and multiple sessions', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 12),
      );
      state = setup.state;
    });

    testWidgets('displays Book not found when bookId does not exist', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: 999),
        ),
      );
      expect(find.text('Book not found.'), findsOneWidget);
    });

    testWidgets('displays Started on and Finished on dates and omits empty notes card', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Finished Tome',
        author: 'Author',
        totalPages: 100,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 100,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );

      expect(find.textContaining('Started on'), findsOneWidget);
      expect(find.textContaining('Finished on'), findsOneWidget);
      expect(find.text('0 pp remaining'), findsOneWidget);
      expect(find.text('Notes'), findsNothing);
    });

    testWidgets('lists multiple sessions newest first and shows total count', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Multi Session',
        author: 'Author',
        totalPages: 300,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 29),
        pagesRead: 25,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 40,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );

      expect(find.text('Reading Sessions (2)'), findsOneWidget);
      expect(find.text('235 pp remaining'), findsOneWidget);
      expect(find.text('+25 pp'), findsOneWidget);
      expect(find.text('+40 pp'), findsOneWidget);
    });

    testWidgets('displays whitespace-only notes as omitted', (tester) async {
      final book = await state.addBook(
        title: 'No Notes',
        author: 'Author',
        totalPages: 120,
        notes: '   ',
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );
      expect(find.text('Notes'), findsNothing);
      expect(find.text('No sessions logged for this book yet.'), findsOneWidget);
    });
  });
}
