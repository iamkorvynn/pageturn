import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/status_badge.dart';

void main() {
  group('StatusBadge dark theme rendering', () {
    testWidgets('renders all BookStatus variants cleanly under Warm Ink dark theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: Scaffold(
            body: Wrap(
              spacing: 8,
              children: [
                for (final status in BookStatus.values)
                  StatusBadge(status: status),
              ],
            ),
          ),
        ),
      );

      for (final status in BookStatus.values) {
        expect(find.text(status.label), findsOneWidget);
      }
      expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
      expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
      expect(find.byIcon(Icons.pause_circle_outline), findsOneWidget);
    });
  });
}
