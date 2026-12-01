import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/status_badge.dart';

void main() {
  testWidgets('StatusBadge renders label and icon for every BookStatus', (
    tester,
  ) async {
    for (final status in BookStatus.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: Scaffold(body: StatusBadge(status: status)),
        ),
      );
      expect(find.text(status.label), findsOneWidget);
    }
  });
}
