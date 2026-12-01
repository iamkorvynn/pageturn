import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/book_progress_bar.dart';

void main() {
  Widget wrap(Widget child, {ThemeData? theme}) => MaterialApp(
    theme: theme ?? PageTurnTheme.light(),
    home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
  );

  group('BookProgressBar edge cases', () {
    testWidgets('clamps negative totalPages and negative currentPage safely', (tester) async {
      await tester.pumpWidget(
        wrap(const BookProgressBar(currentPage: -5, totalPages: -10)),
      );
      expect(find.text('0 / 0 pages'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
    });

    testWidgets('clamps over-total currentPage to totalPages and 100%', (tester) async {
      await tester.pumpWidget(
        wrap(
          const BookProgressBar(currentPage: 350, totalPages: 250),
          theme: PageTurnTheme.dark(),
        ),
      );
      expect(find.text('250 / 250 pages'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('handles zero totalPages without division-by-zero', (tester) async {
      await tester.pumpWidget(
        wrap(const BookProgressBar(currentPage: 10, totalPages: 0)),
      );
      expect(find.text('0 / 0 pages'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
    });
  });
}
