import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/empty_state_view.dart';

void main() {
  group('EmptyStateView edge cases', () {
    testWidgets('omits action button when actionLabel or onAction is missing', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: const Scaffold(
            body: EmptyStateView(
              icon: Icons.menu_book_outlined,
              title: 'Nothing here',
              message: 'Empty shelf.',
              actionLabel: 'Add Book',
            ),
          ),
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('Add Book'), findsNothing);
    });

    testWidgets('invokes onAction when button tapped in dark theme', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.search_off_outlined,
              title: 'No match',
              message: 'Try clearing filters.',
              actionLabel: 'Reset',
              onAction: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Reset'));
      expect(tapped, isTrue);
    });
  });
}
