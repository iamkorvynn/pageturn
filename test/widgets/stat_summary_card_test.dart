import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/stat_summary_card.dart';

void main() {
  testWidgets('StatSummaryCard displays label, value, and optional subtitle', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: const Scaffold(
          body: StatSummaryCard(
            icon: Icons.person_outline,
            label: 'Most-read author',
            value: 'Ursula K. Le Guin',
            subtitle: '340 pages',
          ),
        ),
      ),
    );

    expect(find.text('Most-read author'), findsOneWidget);
    expect(find.text('Ursula K. Le Guin'), findsOneWidget);
    expect(find.text('340 pages'), findsOneWidget);
  });
}
