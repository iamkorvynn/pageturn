import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/screens/log_session_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('LogSessionScreen empty and missing-book guards', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState();
      state = setup.state;
    });

    testWidgets('shows empty-library message when no books exist', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(appState: state),
        ),
      );
      expect(
        find.text('Add a book to your library before logging a reading session.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('save_session_button')),
        findsNothing,
      );
    });

    testWidgets('renders empty-library message cleanly in dark theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: LogSessionScreen(appState: state),
        ),
      );
      expect(find.text('Log Reading Session'), findsOneWidget);
      expect(
        find.text('Add a book to your library before logging a reading session.'),
        findsOneWidget,
      );
    });

    testWidgets('shows safe guard when editing a session whose book was deleted', (
      tester,
    ) async {
      const orphanSession = ReadingSession(
        id: 1,
        bookId: 999,
        sessionDate: 1796100000000,
        pagesRead: 20,
        createdAt: 1796100000000,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LogSessionScreen(
            appState: state,
            existingSession: orphanSession,
          ),
        ),
      );
      expect(
        find.text('Book not found for this reading session.'),
        findsOneWidget,
      );
    });

    testWidgets('shows Edit Session title even when orphan book is missing', (
      tester,
    ) async {
      const orphanSession = ReadingSession(
        id: 2,
        bookId: 404,
        sessionDate: 1796100000000,
        pagesRead: 10,
        createdAt: 1796100000000,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: LogSessionScreen(
            appState: state,
            existingSession: orphanSession,
          ),
        ),
      );
      expect(find.text('Edit Session'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('save_session_button')),
        findsNothing,
      );
    });
  });
}
