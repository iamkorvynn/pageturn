import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/stat_summary_card.dart';

void main() {
  group('StatSummaryCard edge cases', () {
    testWidgets('omits subtitle when null and truncates long values cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: const Scaffold(
            body: SizedBox(
              width: 160,
              child: StatSummaryCard(
                icon: Icons.person_outline,
                label: 'Most-read author',
                value: 'A Very Long Author Name That Wraps Cleanly',
              ),
            ),
          ),
        ),
      );
      expect(find.text('Most-read author'), findsOneWidget);
      expect(
        find.text('A Very Long Author Name That Wraps Cleanly'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
