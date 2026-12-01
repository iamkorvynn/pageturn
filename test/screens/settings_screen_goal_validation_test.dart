import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/settings_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('SettingsScreen daily goal dialog validation', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 9),
      );
      state = setup.state;
    });

    testWidgets('rejects invalid 0 and >10000 daily goals in dialog', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('settings_daily_goal_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.enterText(find.byType(TextFormField), '0');
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Enter at least 1 page'), findsOneWidget);
      expect(state.settings.dailyPageGoal, 20);

      await tester.enterText(find.byType(TextFormField), '10001');
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Enter 10,000 or fewer pages'), findsOneWidget);
      expect(state.settings.dailyPageGoal, 20);
    });

    testWidgets('cancelling daily goal dialog keeps existing goal unchanged', (
      tester,
    ) async {
      await state.updateDailyPageGoal(30);
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('settings_daily_goal_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.enterText(find.byType(TextFormField), '99');
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.settings.dailyPageGoal, 30);
      expect(find.text('30 pages per day'), findsOneWidget);
    });

    testWidgets('updates daily goal and reschedules enabled reminder', (
      tester,
    ) async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 9),
      );
      final s = setup.state;
      await s.setReminderEnabled(true);
      expect(setup.notifications.scheduled, hasLength(1));

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: s),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_daily_goal_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.enterText(find.byType(TextFormField), '55');
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(s.settings.dailyPageGoal, 55);
      expect(setup.notifications.scheduled, hasLength(2));
      expect(setup.notifications.scheduled.last.body, contains('55 pages'));
    });

    testWidgets('accepts minimum goal of 1 page per day', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_daily_goal_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.enterText(find.byType(TextFormField), '1');
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.settings.dailyPageGoal, 1);
      expect(find.text('1 pages per day'), findsOneWidget);
    });

    testWidgets('accepts maximum goal of 10000 pages per day', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: SettingsScreen(appState: state),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_daily_goal_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.enterText(find.byType(TextFormField), '10000');
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.settings.dailyPageGoal, 10000);
      expect(find.text('10000 pages per day'), findsOneWidget);
    });

    testWidgets('rejects empty input in daily goal dialog', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_daily_goal_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.enterText(find.byType(TextFormField), '');
      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(find.text('Enter at least 1 page'), findsOneWidget);
    });
  });
}
