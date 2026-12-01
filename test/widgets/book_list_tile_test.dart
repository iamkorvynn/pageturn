import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/book_list_tile.dart';

void main() {
  testWidgets('BookListTile renders book details and invokes tap callbacks', (
    tester,
  ) async {
    var tapped = false;
    var quickLogged = false;
    const book = Book(
      id: 1,
      title: 'The Left Hand of Darkness',
      author: 'Ursula K. Le Guin',
      totalPages: 300,
      currentPage: 150,
      status: BookStatus.reading,
      coverColor: 0xFF2D4A5E,
      rating: 5,
      createdAt: 100,
      updatedAt: 200,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: Scaffold(
          body: BookListTile(
            book: book,
            onTap: () => tapped = true,
            onQuickLog: () => quickLogged = true,
          ),
        ),
      ),
    );

    expect(find.text('The Left Hand of Darkness'), findsOneWidget);
    expect(find.text('Ursula K. Le Guin'), findsOneWidget);
    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('150 / 300 pages'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNWidgets(5));

    await tester.tap(find.byTooltip('Log reading session'));
    await tester.pump();
    expect(quickLogged, isTrue);

    await tester.tap(find.text('The Left Hand of Darkness'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
