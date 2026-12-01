import 'package:material_ui/material_ui.dart';
import 'package:pageturn/app.dart';
import 'package:pageturn/services/book_repository.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:pageturn/services/notification_service.dart';
import 'package:pageturn/services/reading_tracker_service.dart';
import 'package:pageturn/services/session_repository.dart';
import 'package:pageturn/services/settings_repository.dart';
import 'package:pageturn/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dbHelper = DatabaseHelper();
  final trackerService = ReadingTrackerService(
    bookRepository: BookRepository(dbHelper),
    sessionRepository: SessionRepository(dbHelper),
    settingsRepository: SettingsRepository(dbHelper),
  );
  final notificationService = NotificationService();
  final appState = AppState(
    trackerService: trackerService,
    notificationService: notificationService,
  );
  await appState.initialize();

  runApp(PageTurnApp(appState: appState));
}
