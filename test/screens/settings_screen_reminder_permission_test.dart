import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/settings_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/fake_notification_backend.dart';
import '../helpers/in_memory_repositories.dart';

void main() {
  group('SettingsScreen reminder toggle and time', () {
    late AppState state;
    late FakeNotificationBackend backend;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 9),
      );
      state = setup.state;
      backend = setup.notifications;
    });

    testWidgets('shows permission SnackBar and keeps switch off when denied', (
      tester,
    ) async {
      backend.permissionResult = false;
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
      await tester.pump(const Duration(milliseconds: 150));

      expect(state.settings.reminderEnabled, isFalse);
      expect(find.text('Reminders are off'), findsOneWidget);
      expect(
        find.text(
          'Notification permission is required to enable daily reminders.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('toggling reminder on shows scheduled time in subtitle and off cancels', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );

      expect(find.text('Reminders are off'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_reminder_switch')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.settings.reminderEnabled, isTrue);
      expect(find.textContaining('Scheduled daily at'), findsOneWidget);
      expect(backend.scheduled, hasLength(1));

      await tester.tap(
        find.byKey(const ValueKey<String>('settings_reminder_switch')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.settings.reminderEnabled, isFalse);
      expect(find.text('Reminders are off'), findsOneWidget);
      expect(backend.cancelledIds, isNotEmpty);
    });

    testWidgets('tapping reminder time tile opens TimePickerDialog', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_reminder_time_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
    });

    testWidgets('updating reminder time via AppState updates displayed time', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      await state.updateReminderTime(const TimeOfDay(hour: 7, minute: 15));
      await tester.pump();
      expect(find.textContaining('7:15'), findsOneWidget);
    });

    testWidgets('keeps reminder switch off if backend throws during scheduling', (
      tester,
    ) async {
      backend.throwOnSchedule = true;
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
      await tester.pump(const Duration(milliseconds: 150));

      expect(state.settings.reminderEnabled, isFalse);
      expect(
        find.text(
          'Notification permission is required to enable daily reminders.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('updates reminder schedule when time changes while enabled', (
      tester,
    ) async {
      await state.setReminderEnabled(true);
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      await state.updateReminderTime(const TimeOfDay(hour: 21, minute: 45));
      await tester.pump();
      expect(backend.scheduled, hasLength(2));
      expect(find.textContaining('9:45'), findsNWidgets(2));
    });

    testWidgets('does not schedule reminder when time changes while disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      await state.updateReminderTime(const TimeOfDay(hour: 6, minute: 30));
      await tester.pump();
      expect(backend.scheduled, isEmpty);
      expect(find.text('Reminders are off'), findsOneWidget);
      expect(find.textContaining('6:30'), findsOneWidget);
    });

    testWidgets('renders reminder controls in Warm Ink dark theme cleanly', (
      tester,
    ) async {
      await state.setReminderEnabled(true);
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: SettingsScreen(appState: state),
        ),
      );
      expect(find.text('Daily reading reminder'), findsOneWidget);
      expect(find.textContaining('Scheduled daily at'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
