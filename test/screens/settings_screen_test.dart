import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/screens/settings_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/fake_notification_backend.dart';
import '../helpers/in_memory_repositories.dart';

void main() {
  group('SettingsScreen', () {
    late AppState state;
    late FakeNotificationBackend notifBackend;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 9),
      );
      state = setup.state;
      notifBackend = setup.notifications;
    });

    testWidgets('updates daily page goal via dialog', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );

      expect(find.text('20 pages per day'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_daily_goal_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.enterText(find.byType(TextFormField), '45');
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.settings.dailyPageGoal, 45);
      expect(find.text('45 pages per day'), findsOneWidget);
    });

    testWidgets('toggles daily reminder, changes theme, and clears data', (
      tester,
    ) async {
      await state.addBook(title: 'Dune', author: 'Frank Herbert', totalPages: 400);

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('settings_reminder_switch')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.settings.reminderEnabled, isTrue);
      expect(notifBackend.scheduled, hasLength(1));

      await tester.tap(find.text('Ink'));
      await tester.pump();
      expect(state.settings.themePreference, AppThemePreference.dark);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
        200,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.text('Clear Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.books, isEmpty);
      expect(state.settings, const AppSettings());
      expect(notifBackend.cancelledIds, isNotEmpty);
    });
  });
}
