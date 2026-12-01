import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/book_detail_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('BookDetailScreen interactive rating', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState();
      state = setup.state;
    });

    testWidgets('sets rating from null when tapping a star', (tester) async {
      final book = await state.addBook(
        title: 'Rateable Book',
        author: 'Author',
        totalPages: 180,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );
      expect(state.bookById(book.id!)!.rating, isNull);
      await tester.tap(find.byKey(const ValueKey<String>('rating_star_4')));
      await tester.pump();
      expect(state.bookById(book.id!)!.rating, 4);
    });

    testWidgets('changes existing rating from 4 to 5 when tapping star 5', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Rateable Book',
        author: 'Author',
        totalPages: 180,
        rating: 4,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );
      await tester.tap(find.byKey(const ValueKey<String>('rating_star_5')));
      await tester.pump();
      expect(state.bookById(book.id!)!.rating, 5);
    });

    testWidgets('clears rating when tapping currently active star', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Rateable Book',
        author: 'Author',
        totalPages: 180,
        rating: 3,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: BookDetailScreen(appState: state, bookId: book.id!),
        ),
      );
      await tester.tap(find.byKey(const ValueKey<String>('rating_star_3')));
      await tester.pump();
      expect(state.bookById(book.id!)!.rating, isNull);
    });
  });
}
