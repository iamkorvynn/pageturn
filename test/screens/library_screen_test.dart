import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/library_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('LibraryScreen', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 10),
      );
      state = setup.state;
    });

    testWidgets('shows empty state with no demo data initially', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );

      expect(find.text('Your shelf is empty'), findsOneWidget);
      expect(find.text('Add Your First Book'), findsOneWidget);
      expect(find.text('0 / 20 pages (20 to go)'), findsOneWidget);
    });

    testWidgets('renders books and supports search, filter, and sort', (
      tester,
    ) async {
      await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 412,
        status: BookStatus.reading,
      );
      await state.addBook(
        title: 'Foundation',
        author: 'Isaac Asimov',
        totalPages: 255,
        status: BookStatus.finished,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );

      expect(find.byType(SliverGrid), findsOneWidget);
      expect(find.text('Dune'), findsOneWidget);
      expect(find.text('Foundation'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'asimov');
      await tester.pump();
      expect(find.text('Foundation'), findsOneWidget);
      expect(find.text('Dune'), findsNothing);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(find.text('Dune'), findsOneWidget);

      await tester.tap(find.text('Finished').first);
      await tester.pump();
      expect(find.text('Foundation'), findsOneWidget);
      expect(find.text('Dune'), findsNothing);
    });

    testWidgets('shows filtered empty state and clears filters', (tester) async {
      await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 412,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: LibraryScreen(appState: state),
        ),
      );

      await tester.enterText(find.byType(TextField), 'nomatch');
      await tester.pump();
      expect(find.text('No books match your filters'), findsOneWidget);

      await tester.tap(find.text('Clear Filters'));
      await tester.pump();
      expect(find.text('Dune'), findsOneWidget);
    });
  });
}
