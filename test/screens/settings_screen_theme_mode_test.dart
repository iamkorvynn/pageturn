import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/app.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/screens/settings_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('SettingsScreen theme mode switching', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState();
      state = setup.state;
    });

    testWidgets('switches between System, Paper (Light), and Ink (Dark) preferences', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );

      expect(state.settings.themePreference, AppThemePreference.system);

      await tester.tap(find.text('Paper'));
      await tester.pump();
      expect(state.settings.themePreference, AppThemePreference.light);

      await tester.tap(find.text('Ink'));
      await tester.pump();
      expect(state.settings.themePreference, AppThemePreference.dark);

      await tester.tap(find.text('System'));
      await tester.pump();
      expect(state.settings.themePreference, AppThemePreference.system);
    });

    testWidgets('changing theme in Settings tab updates PageTurnApp themeMode live', (
      tester,
    ) async {
      await tester.pumpWidget(PageTurnApp(appState: state));
      await tester.tap(find.text('Settings'));
      await tester.pump();

      await tester.tap(find.text('Ink'));
      await tester.pump();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
    });

    testWidgets('renders SettingsScreen footer and all section headers in dark theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: SettingsScreen(appState: state),
        ),
      );
      expect(find.text('Reading Goal'), findsOneWidget);
      expect(find.text('Daily Reminder'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('PageTurn • Local-only reading tracker'),
        200,
      );
      expect(find.text('Data & Storage'), findsOneWidget);
      expect(find.text('PageTurn • Local-only reading tracker'), findsOneWidget);
    });

    testWidgets('persists Paper themeMode in PageTurnApp and resets to System on clearAllData', (
      tester,
    ) async {
      await tester.pumpWidget(PageTurnApp(appState: state));
      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.tap(find.text('Paper'));
      await tester.pump();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.light,
      );

      await state.clearAllData();
      await tester.pump();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.system,
      );
    });

    testWidgets('renders default reminder time 8:00 PM on initial SettingsScreen', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      expect(find.text('Reminder time'), findsOneWidget);
      expect(find.textContaining('8:00'), findsOneWidget);
    });

    testWidgets('displays custom daily goal subtitle immediately on load', (
      tester,
    ) async {
      await state.updateDailyPageGoal(75);
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      expect(find.text('75 pages per day'), findsOneWidget);
    });

    testWidgets('persists Ink dark theme across HomeShell tabs', (tester) async {
      await tester.pumpWidget(PageTurnApp(appState: state));
      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.tap(find.text('Ink'));
      await tester.pump();
      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
    });

    testWidgets('supports tapping System after Paper and Ink', (tester) async {
      await state.updateThemePreference(AppThemePreference.dark);
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: SettingsScreen(appState: state),
        ),
      );
      await tester.tap(find.text('System'));
      await tester.pump();
      expect(state.settings.themePreference, AppThemePreference.system);
    });
  });
}
