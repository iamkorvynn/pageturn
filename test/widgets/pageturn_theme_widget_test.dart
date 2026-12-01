import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

void main() {
  group('PageTurnTheme widget rendering', () {
    for (final entry in <(String, ThemeData)>[
      ('light', PageTurnTheme.light()),
      ('dark', PageTurnTheme.dark()),
    ]) {
      testWidgets('renders Card, TextField, and NavigationBar in ${entry.$1} theme', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: entry.$2,
            home: Scaffold(
              appBar: AppBar(title: const Text('PageTurn')),
              body: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: Text('Paper Card'),
                      ),
                    ),
                    SizedBox(height: 12),
                    TextField(decoration: InputDecoration(labelText: 'Search')),
                  ],
                ),
              ),
              bottomNavigationBar: NavigationBar(
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.book), label: 'Library'),
                  NavigationDestination(
                    icon: Icon(Icons.bar_chart),
                    label: 'Stats',
                  ),
                ],
              ),
            ),
          ),
        );
        expect(find.text('Paper Card'), findsOneWidget);
        expect(find.text('Search'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
