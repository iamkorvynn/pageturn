import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/services/notification_service.dart';
import 'package:pageturn/services/reading_tracker_service.dart';
import 'package:pageturn/state/app_state.dart';

import '../helpers/fake_notification_backend.dart';
import '../helpers/in_memory_repositories.dart';

void main() {
  group('AppState initialization', () {
    test('loads persisted settings and schedules reminder only when enabled', () async {
      final settingsRepo = InMemorySettingsRepository();
      await settingsRepo.saveSettings(
        const AppSettings(
          dailyPageGoal: 35,
          reminderEnabled: true,
          reminderHour: 21,
          reminderMinute: 15,
        ),
      );
      final notifBackend = FakeNotificationBackend();
      final now = DateTime(2026, 12, 1, 9, 0);
      final state = AppState(
        trackerService: ReadingTrackerService(
          bookRepository: InMemoryBookRepository(),
          sessionRepository: InMemorySessionRepository(),
          settingsRepository: settingsRepo,
          nowProvider: () => now,
        ),
        notificationService: NotificationService(
          backend: notifBackend,
          nowProvider: () => now,
        ),
        nowProvider: () => now,
      );

      var notifications = 0;
      state.addListener(() => notifications++);
      await state.initialize();

      expect(state.isLoading, isFalse);
      expect(state.settings.dailyPageGoal, 35);
      expect(notifBackend.scheduled, hasLength(1));
      expect(notifBackend.scheduled.first.body, contains('35 pages'));
      expect(notifications, greaterThanOrEqualTo(2));
    });

    test('does not schedule reminder on initialize when reminderEnabled is false', () async {
      final setup = await createWidgetTestAppState();
      expect(setup.state.isLoading, isFalse);
      expect(setup.state.books, isEmpty);
      expect(setup.notifications.scheduled, isEmpty);
    });
  });
}
