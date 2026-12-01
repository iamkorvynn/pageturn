import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/screens/settings_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('SettingsScreen clear data confirmation and cancellation', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10),
      );
      state = setup.state;
    });

    testWidgets('cancelling Clear all data dialog preserves books, sessions, and settings', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Preserved Book',
        author: 'Author',
        totalPages: 250,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 40,
      );
      await state.updateDailyPageGoal(35);

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
        200,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Clear all data?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.books, hasLength(1));
      expect(state.sessions, hasLength(1));
      expect(state.settings.dailyPageGoal, 35);
    });

    testWidgets('confirming Clear all data shows SnackBar and resets settings', (
      tester,
    ) async {
      await state.addBook(title: 'Temp', author: 'Author', totalPages: 100);
      await state.updateDailyPageGoal(50);

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
        200,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Clear Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.books, isEmpty);
      expect(state.settings, const AppSettings());
      expect(find.text('All local reading data cleared.'), findsOneWidget);
    });

    testWidgets('renders Clear all data tile in dark theme without error', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: SettingsScreen(appState: state),
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
        200,
      );
      expect(find.text('Clear all data'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('clearing all data also disables reminder and resets Stats and Library', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Reset Me',
        author: 'Author',
        totalPages: 120,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 30,
      );
      await state.setReminderEnabled(true);

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
        200,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Clear Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.books, isEmpty);
      expect(state.sessions, isEmpty);
      expect(state.settings.reminderEnabled, isFalse);
      expect(state.stats.totalPagesRead, 0);
      expect(state.streak.currentStreak, 0);
    });

    testWidgets('tapping barrier outside Clear all data dialog preserves data', (
      tester,
    ) async {
      await state.addBook(title: 'Safe', author: 'Author', totalPages: 100);
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
        200,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.books, hasLength(1));
    });

    testWidgets('clearing empty library still resets custom goal and theme safely', (
      tester,
    ) async {
      await state.updateDailyPageGoal(80);
      await state.updateThemePreference(AppThemePreference.dark);

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
        200,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Clear Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(state.settings, const AppSettings());
      expect(find.text('20 pages per day'), findsOneWidget);
    });

    testWidgets('shows warning copy inside Clear all data dialog', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: SettingsScreen(appState: state),
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
        200,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_clear_data_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(
        find.text(
          'This permanently deletes every book, reading session, streak, and resets settings.',
        ),
        findsOneWidget,
      );
    });
  });
}
