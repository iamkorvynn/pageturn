import 'package:pageturn/services/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;

class FakeNotificationBackend implements NotificationBackend {
  bool initialized = false;
  bool permissionResult = true;
  bool throwOnSchedule = false;
  final List<({int id, String title, String body, tz.TZDateTime scheduledDate})>
  scheduled = [];
  final List<int> cancelledIds = [];

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Future<bool> requestPermission() async => permissionResult;

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
  }) async {
    if (throwOnSchedule) {
      throw StateError('Scheduling failed');
    }
    scheduled.add((
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
    ));
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }
}
