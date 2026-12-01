import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('AppState settings and reminder scheduling', () {
    test('reschedules reminder on goal/time change only when enabled', () async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10, 0),
      );
      final state = setup.state;
      final backend = setup.notifications;

      await state.updateDailyPageGoal(25);
      await state.updateReminderTime(const TimeOfDay(hour: 19, minute: 30));
      expect(backend.scheduled, isEmpty);

      expect(await state.setReminderEnabled(true), isTrue);
      expect(backend.scheduled, hasLength(1));

      await state.updateDailyPageGoal(40);
      expect(backend.scheduled, hasLength(2));
      expect(backend.scheduled.last.body, contains('40 pages'));

      await state.updateReminderTime(const TimeOfDay(hour: 21, minute: 0));
      expect(backend.scheduled, hasLength(3));
      expect(state.settings.reminderHour, 21);
      expect(state.settings.reminderMinute, 0);

      expect(await state.setReminderEnabled(false), isTrue);
      expect(state.settings.reminderEnabled, isFalse);
      expect(backend.cancelledIds, isNotEmpty);
    });

    test('keeps reminderEnabled false when permission is denied', () async {
      final setup = await createWidgetTestAppState();
      setup.notifications.permissionResult = false;
      final ok = await setup.state.setReminderEnabled(true);
      expect(ok, isFalse);
      expect(setup.state.settings.reminderEnabled, isFalse);
    });
  });
}
