import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/book_list_tile.dart';

void main() {
  group('BookListTile edge cases', () {
    testWidgets('omits quick-log icon and rating stars when unset', (tester) async {
      const book = Book(
        id: 1,
        title: 'Unread Classic',
        author: 'Jane Austen',
        totalPages: 320,
        status: BookStatus.wantToRead,
        createdAt: 1,
        updatedAt: 1,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: Scaffold(
            body: BookListTile(book: book, onTap: () {}),
          ),
        ),
      );

      expect(find.text('Unread Classic'), findsOneWidget);
      expect(find.text('Jane Austen'), findsOneWidget);
      expect(find.byTooltip('Log reading session'), findsNothing);
      expect(find.byIcon(Icons.star), findsNothing);
    });

    testWidgets('renders rating, cover color, and dark theme cleanly', (tester) async {
      const book = Book(
        id: 2,
        title: 'The Overstory',
        author: 'Richard Powers',
        totalPages: 502,
        currentPage: 502,
        status: BookStatus.finished,
        coverColor: 0xFF3E5C46,
        rating: 4,
        createdAt: 1,
        updatedAt: 1,
      );
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: Scaffold(
            body: BookListTile(
              book: book,
              onTap: () => tapped = true,
              onQuickLog: () {},
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.star), findsNWidgets(4));
      expect(find.text('100%'), findsOneWidget);
      await tester.tap(find.text('The Overstory'));
      expect(tapped, isTrue);
    });
  });
}
