import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/services/notification_service.dart';

void main() {
  group('NotificationService.nextDailyTriggerLocal bounds', () {
    test('clamps out-of-range hour and minute safely', () {
      final now = DateTime(2026, 12, 1, 10, 0);
      final low = NotificationService.nextDailyTriggerLocal(
        hour: -3,
        minute: -15,
        now: now,
      );
      expect(low, DateTime(2026, 12, 2, 0, 0));

      final high = NotificationService.nextDailyTriggerLocal(
        hour: 30,
        minute: 95,
        now: now,
      );
      expect(high, DateTime(2026, 12, 1, 23, 59));
    });

    test('rolls cleanly over month and year boundary at Dec 31 23:59', () {
      final now = DateTime(2026, 12, 31, 23, 59);
      final next = NotificationService.nextDailyTriggerLocal(
        hour: 20,
        minute: 0,
        now: now,
      );
      expect(next, DateTime(2027, 1, 1, 20, 0));
    });
  });
}
