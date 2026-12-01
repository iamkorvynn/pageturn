import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/home_shell.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('HomeShell state preservation and cross-tab updates', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 11),
      );
      state = setup.state;
    });

    testWidgets('preserves Library search input across tab switches', (
      tester,
    ) async {
      await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 412,
      );
      await state.addBook(
        title: 'Foundation',
        author: 'Isaac Asimov',
        totalPages: 255,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: HomeShell(appState: state),
        ),
      );

      await tester.enterText(find.byType(TextField), 'dune');
      await tester.pump();
      expect(find.text('Foundation'), findsNothing);

      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.text('Reading Stats'), findsOneWidget);

      await tester.tap(find.text('Library'));
      await tester.pump();
      expect(find.text('Dune'), findsOneWidget);
      expect(find.text('Foundation'), findsNothing);
    });

    testWidgets('updating daily goal in Settings updates Library banner and Stats chart', (
      tester,
    ) async {
      await state.addBook(
        title: 'Goal Sync',
        author: 'Author',
        totalPages: 200,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: HomeShell(appState: state),
        ),
      );
      expect(find.text('0 / 20 pages (20 to go)'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('settings_daily_goal_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.enterText(find.byType(TextFormField), '50');
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.text('Library'));
      await tester.pump();
      expect(find.text('0 / 50 pages (50 to go)'), findsOneWidget);

      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.text('Goal: 50 pp/day'), findsOneWidget);
    });

    testWidgets('renders all three navigation destinations with icons', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: HomeShell(appState: state),
        ),
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(3));
    });

    testWidgets('clears Library search when Clear all data is confirmed in Settings tab', (
      tester,
    ) async {
      await state.addBook(title: 'Dune', author: 'Frank Herbert', totalPages: 412);
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: HomeShell(appState: state),
        ),
      );
      await tester.enterText(find.byType(TextField), 'dune');
      await tester.pump();

      await tester.tap(find.text('Settings'));
      await tester.pump();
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

      await tester.tap(find.text('Library'));
      await tester.pump();
      expect(find.text('Your shelf is empty'), findsOneWidget);
      expect(state.searchQuery, isEmpty);
    });

    testWidgets('maintains selected Stats window 30d when switching tabs', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: HomeShell(appState: state),
        ),
      );
      await tester.tap(find.text('Stats'));
      await tester.pump();
      await tester.ensureVisible(find.text('30d'));
      await tester.pump();
      await tester.tap(find.text('30d'));
      await tester.pump();
      expect(find.textContaining('Last 30 days'), findsOneWidget);

      await tester.tap(find.text('Library'));
      await tester.pump();
      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.textContaining('Last 30 days'), findsOneWidget);
    });

    testWidgets('updates Stats tab immediately after logging session in Library', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Cross Tab Book',
        author: 'Author X',
        totalPages: 200,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: HomeShell(appState: state),
        ),
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 25,
      );
      await tester.pump();
      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.text('Logged today'), findsOneWidget);
      expect(find.text('1 day'), findsNWidgets(2));
    });

    testWidgets('switching tabs in dark theme works smoothly without errors', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: HomeShell(appState: state),
        ),
      );
      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.text('Reading Stats'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pump();
      expect(find.text('Daily page goal'), findsOneWidget);

      await tester.tap(find.text('Library'));
      await tester.pump();
      expect(find.text('PageTurn'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
