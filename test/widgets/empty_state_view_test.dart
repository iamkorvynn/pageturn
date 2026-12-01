import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/empty_state_view.dart';

void main() {
  testWidgets('EmptyStateView renders title, message, and optional action', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: Scaffold(
          body: EmptyStateView(
            icon: Icons.menu_book,
            title: 'No books yet',
            message: 'Add a book to begin tracking.',
            actionLabel: 'Add Book',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('No books yet'), findsOneWidget);
    expect(find.text('Add a book to begin tracking.'), findsOneWidget);
    await tester.tap(find.text('Add Book'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
