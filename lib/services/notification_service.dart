import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Thin abstraction over notification scheduling for testability.
abstract class NotificationBackend {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
  });
  Future<void> cancel(int id);
}

/// Real `flutter_local_notifications` implementation for Android/mobile.
class FlutterLocalNotificationBackend implements NotificationBackend {
  FlutterLocalNotificationBackend([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String channelId = 'pageturn_daily_reminder';
  static const String channelName = 'Daily Reading Reminder';
  static const String channelDescription =
      'Daily reminder to log your reading pages in PageTurn';

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? true;
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);
}

/// Coordinates initializing timezones and managing the daily reading reminder.
class NotificationService {
  NotificationService({
    NotificationBackend? backend,
    DateTime Function()? nowProvider,
  }) : _backend = backend ?? FlutterLocalNotificationBackend(),
       _now = nowProvider ?? DateTime.now;

  static const int dailyReminderId = 1001;

  final NotificationBackend _backend;
  final DateTime Function() _now;
  bool _tzInitialized = false;

  /// Ensures timezone database and notification backend are ready.
  Future<void> initialize() async {
    _ensureTimeZonesInitialized();
    try {
      await _backend.initialize();
    } catch (_) {
      // Safe no-op if platform implementation is unavailable in tests.
    }
  }

  void _ensureTimeZonesInitialized() {
    if (_tzInitialized) return;
    tz_data.initializeTimeZones();
    _tzInitialized = true;
  }

  /// Computes the next local [DateTime] strictly after [now] for [hour]:[minute].
  static DateTime nextDailyTriggerLocal({
    required int hour,
    required int minute,
    required DateTime now,
  }) {
    final h = hour.clamp(0, 23);
    final m = minute.clamp(0, 59);
    final candidate = DateTime(now.year, now.month, now.day, h, m);
    if (candidate.isAfter(now)) {
      return candidate;
    }
    return DateTime(now.year, now.month, now.day + 1, h, m);
  }

  /// Requests notification permissions when supported and schedules the daily
  /// reading reminder at [hour]:[minute] local time.
  Future<bool> scheduleDailyReminder({
    required int hour,
    required int minute,
    int dailyGoal = 20,
  }) async {
    await initialize();
    var granted = true;
    try {
      granted = await _backend.requestPermission();
    } catch (_) {
      granted = true;
    }
    if (!granted) {
      return false;
    }

    final nextLocal = nextDailyTriggerLocal(
      hour: hour,
      minute: minute,
      now: _now(),
    );
    final scheduledUtc = tz.TZDateTime.from(nextLocal.toUtc(), tz.UTC);

    try {
      await _backend.scheduleDaily(
        id: dailyReminderId,
        title: 'Time to read',
        body: 'Keep your streak going — aim for $dailyGoal pages today.',
        scheduledDate: scheduledUtc,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Cancels the scheduled daily reading reminder.
  Future<void> cancelDailyReminder() async {
    await initialize();
    try {
      await _backend.cancel(dailyReminderId);
    } catch (_) {
      // Safe no-op when unsupported.
    }
  }
}
