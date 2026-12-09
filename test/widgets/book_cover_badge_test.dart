import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/book_cover_badge.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: PageTurnTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );

  group('BookCoverBadge', () {
    testWidgets('renders uppercase title initial and question mark when empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const BookCoverBadge(title: 'dune', coverColor: 0xFF8C3B2B)),
      );
      expect(find.text('D'), findsOneWidget);

      await tester.pumpWidget(wrap(const BookCoverBadge(title: '   ')));
      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('renders full serif title, author, and footer in full-cover mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const BookCoverBadge(
            title: 'Atomic Habits',
            author: 'James Clear',
            coverColor: 0xFF8C3B2B,
            width: 160,
            height: 220,
            showFullTitle: true,
            categoryLabel: 'Reading',
            footerLabel: '320 pp.',
          ),
        ),
      );

      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('James Clear'), findsOneWidget);
      expect(find.text('READING'), findsOneWidget);
      expect(find.text('320 pp.'), findsOneWidget);
    });
  });
}
