import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/services/notification_service.dart';

import '../helpers/fake_notification_backend.dart';

void main() {
  group('NotificationService', () {
    test('nextDailyTriggerLocal picks today when target time is in future', () {
      final now = DateTime(2026, 12, 1, 14, 30);
      final next = NotificationService.nextDailyTriggerLocal(
        hour: 20,
        minute: 0,
        now: now,
      );
      expect(next, DateTime(2026, 12, 1, 20, 0));
    });

    test('nextDailyTriggerLocal picks tomorrow when target time has passed or matches now', () {
      final nowAfter = DateTime(2026, 12, 1, 21, 0);
      expect(
        NotificationService.nextDailyTriggerLocal(
          hour: 20,
          minute: 0,
          now: nowAfter,
        ),
        DateTime(2026, 12, 2, 20, 0),
      );

      final nowExact = DateTime(2026, 12, 1, 20, 0);
      expect(
        NotificationService.nextDailyTriggerLocal(
          hour: 20,
          minute: 0,
          now: nowExact,
        ),
        DateTime(2026, 12, 2, 20, 0),
      );
    });

    test('scheduleDailyReminder initializes backend and schedules reminder', () async {
      final backend = FakeNotificationBackend();
      final service = NotificationService(
        backend: backend,
        nowProvider: () => DateTime(2026, 12, 1, 9, 0),
      );

      final ok = await service.scheduleDailyReminder(
        hour: 20,
        minute: 15,
        dailyGoal: 25,
      );
      expect(ok, isTrue);
      expect(backend.initialized, isTrue);
      expect(backend.scheduled, hasLength(1));
      expect(backend.scheduled.first.id, NotificationService.dailyReminderId);
      expect(backend.scheduled.first.body, contains('25 pages'));
    });

    test('scheduleDailyReminder returns false when permission denied or error thrown', () async {
      final backend = FakeNotificationBackend()..permissionResult = false;
      final service = NotificationService(backend: backend);

      expect(
        await service.scheduleDailyReminder(hour: 20, minute: 0),
        isFalse,
      );
      expect(backend.scheduled, isEmpty);

      backend.permissionResult = true;
      backend.throwOnSchedule = true;
      expect(
        await service.scheduleDailyReminder(hour: 20, minute: 0),
        isFalse,
      );
    });

    test('cancelDailyReminder cancels dailyReminderId', () async {
      final backend = FakeNotificationBackend();
      final service = NotificationService(backend: backend);

      await service.cancelDailyReminder();
      expect(backend.initialized, isTrue);
      expect(backend.cancelledIds, [NotificationService.dailyReminderId]);
    });
  });
}
