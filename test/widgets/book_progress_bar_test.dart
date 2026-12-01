import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/book_progress_bar.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: PageTurnTheme.light(),
    home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
  );

  group('BookProgressBar', () {
    testWidgets('displays page ratio and percentage for partial progress', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const BookProgressBar(currentPage: 75, totalPages: 300)),
      );
      expect(find.text('75 / 300 pages'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);
    });

    testWidgets('displays 0% and 100% correctly', (tester) async {
      await tester.pumpWidget(
        wrap(const BookProgressBar(currentPage: 0, totalPages: 200)),
      );
      expect(find.text('0 / 200 pages'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);

      await tester.pumpWidget(
        wrap(
          const BookProgressBar(
            currentPage: 200,
            totalPages: 200,
            isFinished: true,
          ),
        ),
      );
      expect(find.text('200 / 200 pages'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });
  });
}
