import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/stats_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('StatsScreen', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 14),
      );
      state = setup.state;
    });

    testWidgets('shows zeroed stats and dashes when no data exists', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );

      expect(find.text('Reading Streaks'), findsOneWidget);
      expect(find.text('Daily Goal'), findsOneWidget);
      expect(find.text('0 / 20 pages'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Pages per Day'), 200);
      expect(find.text('Pages per Day'), findsOneWidget);
      expect(find.text('No pages logged in this period.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Most-read author'),
        200,
      );
      expect(find.text('—'), findsNWidgets(2));
    });

    testWidgets('displays populated stats and toggles 7d/30d window', (
      tester,
    ) async {
      final book = await state.addBook(
        title: 'Earthsea',
        author: 'Ursula K. Le Guin',
        totalPages: 180,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 20),
        pagesRead: 60,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 120,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatsScreen(appState: state),
        ),
      );

      await tester.ensureVisible(
        find.textContaining('Daily Log (Last 7 days'),
      );
      expect(find.textContaining('Daily Log (Last 7 days'), findsOneWidget);
      expect(find.text('120 pp'), findsOneWidget);
      expect(find.text('60 pp'), findsNothing);

      await tester.ensureVisible(find.text('30d'));
      await tester.pump();
      await tester.tap(find.text('30d'));
      await tester.pump();

      expect(find.textContaining('Daily Log (Last 30 days'), findsOneWidget);
      await tester.ensureVisible(find.text('60 pp'));
      expect(find.text('60 pp'), findsOneWidget);

      await tester.ensureVisible(find.text('Most-read author'));
      expect(find.text('180'), findsOneWidget);
      expect(find.text('Ursula K. Le Guin'), findsOneWidget);
      expect(find.text('180 pages'), findsOneWidget);
    });
  });
}
