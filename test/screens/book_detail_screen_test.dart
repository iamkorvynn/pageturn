import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/book_detail_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('BookDetailScreen', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10),
      );
      state = setup.state;
    });

    testWidgets('displays book details, notes, sessions, and deletes session', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Project Hail Mary',
        author: 'Andy Weir',
        totalPages: 496,
        rating: 5,
        notes: 'Rocky is the best.',
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 40,
        note: 'Chapter 1-3',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );

      expect(find.text('Project Hail Mary'), findsNWidgets(1));
      expect(find.text('Andy Weir'), findsOneWidget);
      expect(find.text('496 pp.'), findsOneWidget);
      expect(find.text('Rocky is the best.'), findsOneWidget);
      expect(find.text('40 / 496 pages'), findsOneWidget);
      expect(find.text('+40 pp'), findsOneWidget);
      expect(find.text('Chapter 1-3'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete session'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.bookById(book.id!)!.currentPage, 0);
      expect(find.text('No sessions logged for this book yet.'), findsOneWidget);
    });

    testWidgets('deletes book via confirmation dialog and pops', (tester) async {
      final book = await state.addBook(
        title: 'Short Story',
        author: 'Author',
        totalPages: 50,
        status: BookStatus.reading,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          BookDetailScreen(appState: state, bookId: book.id!),
                    ),
                  );
                },
                child: const Text('Open Detail'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Detail'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Short Story'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete book'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(state.books, isEmpty);
      expect(find.text('Open Detail'), findsOneWidget);
    });
  });
}
