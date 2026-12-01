import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/home_shell.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('HomeShell', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState();
      state = setup.state;
    });

    testWidgets('switches between Library, Stats, and Settings tabs', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: HomeShell(appState: state),
        ),
      );

      expect(find.text('PageTurn'), findsOneWidget);
      expect(find.text('Your shelf is empty'), findsOneWidget);

      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.text('Reading Stats'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pump();
      expect(find.text('Daily page goal'), findsOneWidget);

      await tester.tap(find.text('Library'));
      await tester.pump();
      expect(find.text('Your shelf is empty'), findsOneWidget);
    });
  });
}
