import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/library_screen.dart';
import 'package:pageturn/services/notification_service.dart';
import 'package:pageturn/services/reading_tracker_service.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/fake_notification_backend.dart';
import '../helpers/in_memory_repositories.dart';

void main() {
  group('LibraryScreen loading and empty CTA', () {
    testWidgets('shows progress indicator before AppState.initialize completes', (
      tester,
    ) async {
      final state = AppState(
        trackerService: ReadingTrackerService(
          bookRepository: InMemoryBookRepository(),
          sessionRepository: InMemorySessionRepository(),
          settingsRepository: InMemorySettingsRepository(),
        ),
        notificationService: NotificationService(
          backend: FakeNotificationBackend(),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await state.initialize();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Your shelf is empty'), findsOneWidget);
    });

    testWidgets('Add Your First Book button opens AddEditBookScreen', (
      tester,
    ) async {
      final setup = await createWidgetTestAppState();
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: setup.state),
        ),
      );

      await tester.tap(find.text('Add Your First Book'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Add to Library'), findsOneWidget);
    });

    testWidgets('Add Book FAB opens AddEditBookScreen', (tester) async {
      final setup = await createWidgetTestAppState();
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: LibraryScreen(appState: setup.state),
        ),
      );

      await tester.tap(find.byKey(const ValueKey<String>('add_book_fab')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Add to Library'), findsOneWidget);
    });

    testWidgets('hides Log pages button in DailyGoalBanner when library is empty', (
      tester,
    ) async {
      final setup = await createWidgetTestAppState();
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: setup.state),
        ),
      );
      expect(find.text('Log pages'), findsNothing);
      expect(find.text('0 d streak'), findsOneWidget);
    });
  });
}
