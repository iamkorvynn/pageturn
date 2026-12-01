import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/app.dart';
import 'package:pageturn/models/app_settings.dart';

import 'helpers/in_memory_repositories.dart';

void main() {
  testWidgets('PageTurnApp starts empty and updates theme mode dynamically', (
    tester,
  ) async {
    final setup = await createWidgetTestAppState();
    final state = setup.state;

    await tester.pumpWidget(PageTurnApp(appState: state));

    expect(find.text('PageTurn'), findsOneWidget);
    expect(find.text('Your shelf is empty'), findsOneWidget);

    await state.updateThemePreference(AppThemePreference.dark);
    await tester.pump();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
