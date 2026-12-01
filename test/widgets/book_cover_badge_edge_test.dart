import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/book_cover_badge.dart';

void main() {
  Widget wrap(Widget child, {ThemeData? theme}) => MaterialApp(
    theme: theme ?? PageTurnTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );

  group('BookCoverBadge edge cases', () {
    testWidgets('uses uppercase initial and handles whitespace-only title', (tester) async {
      await tester.pumpWidget(wrap(const BookCoverBadge(title: '  piranesi')));
      expect(find.text('P'), findsOneWidget);

      await tester.pumpWidget(wrap(const BookCoverBadge(title: '   \t ')));
      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('applies custom dimensions and semantics label for swatch color', (tester) async {
      await tester.pumpWidget(
        wrap(
          const BookCoverBadge(
            title: 'Dune',
            coverColor: 0xFF8C3B2B,
            width: 64,
            height: 92,
          ),
          theme: PageTurnTheme.dark(),
        ),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == 'Book cover (Terracotta)',
        ),
        findsOneWidget,
      );
      final size = tester.getSize(find.byType(BookCoverBadge));
      expect(size.width, 64);
      expect(size.height, 92);
    });
  });
}
