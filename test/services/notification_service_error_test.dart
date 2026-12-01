import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/services/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;

import '../helpers/fake_notification_backend.dart';

class _ThrowingBackend implements NotificationBackend {
  @override
  Future<void> initialize() async => throw StateError('Init failed');

  @override
  Future<bool> requestPermission() async => throw StateError('Perm failed');

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
  }) async => throw StateError('Schedule failed');

  @override
  Future<void> cancel(int id) async => throw StateError('Cancel failed');
}

void main() {
  group('NotificationService error and permission handling', () {
    test('returns false when permission is denied and skips scheduling', () async {
      final backend = FakeNotificationBackend()..permissionResult = false;
      final service = NotificationService(
        backend: backend,
        nowProvider: () => DateTime(2026, 12, 1, 9, 0),
      );
      final ok = await service.scheduleDailyReminder(hour: 20, minute: 0);
      expect(ok, isFalse);
      expect(backend.scheduled, isEmpty);
    });

    test('catches backend schedule errors and returns false safely', () async {
      final backend = FakeNotificationBackend()..throwOnSchedule = true;
      final service = NotificationService(
        backend: backend,
        nowProvider: () => DateTime(2026, 12, 1, 9, 0),
      );
      final ok = await service.scheduleDailyReminder(hour: 20, minute: 0);
      expect(ok, isFalse);
    });

    test('handles throwing backend during initialize and cancel without crashing', () async {
      final service = NotificationService(
        backend: _ThrowingBackend(),
        nowProvider: () => DateTime(2026, 12, 1, 9, 0),
      );
      await service.initialize();
      await service.cancelDailyReminder();
      expect(await service.scheduleDailyReminder(hour: 20, minute: 0), isFalse);
    });
  });
}
