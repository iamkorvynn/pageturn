import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/screens/add_edit_book_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/cover_palette.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('AddEditBookScreen metadata', () {
    late AppState state;

    setUp(() async {
      final setup = await createWidgetTestAppState();
      state = setup.state;
    });

    Future<void> fillRequired(WidgetTester tester) async {
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_title_field')),
        'Infinite Jest',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_author_field')),
        'David Foster Wallace',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_pages_field')),
        '1079',
      );
    }

    testWidgets('saves Did Not Finish status and multiline notes', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state),
        ),
      );
      await fillRequired(tester);
      await tester.tap(find.text('Did Not Finish'));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey<String>('book_notes_field')),
        'Line 1\nLine 2',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.books.first.status, BookStatus.didNotFinish);
      expect(state.books.first.notes, 'Line 1\nLine 2');
    });

    testWidgets('selects cover color swatch and persists it', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state),
        ),
      );
      await fillRequired(tester);
      final swatch = CoverPalette.swatches[2];
      await tester.ensureVisible(
        find.byKey(ValueKey<String>('cover_color_${swatch.value}')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(ValueKey<String>('cover_color_${swatch.value}')),
      );
      await tester.pump();

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.books.first.coverColor, swatch.value);
    });

    testWidgets('sets and clears rating before saving', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state),
        ),
      );
      await fillRequired(tester);
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('rating_star_4')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('rating_star_4')));
      await tester.pump();
      expect(find.text('Clear'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(find.text('Clear'), findsNothing);

      await tester.tap(find.byKey(const ValueKey<String>('rating_star_5')));
      await tester.pump();

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.books.first.rating, 5);
    });

    testWidgets('creates Reading book with startedAt timestamp', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: AddEditBookScreen(appState: state),
        ),
      );
      await fillRequired(tester);
      await tester.tap(find.text('Reading'));
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.books.first.status, BookStatus.reading);
      expect(state.books.first.startedAt, isNotNull);
    });

    testWidgets('creates Finished book with finishedAt timestamp', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: AddEditBookScreen(appState: state),
        ),
      );
      await fillRequired(tester);
      await tester.tap(find.text('Finished'));
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save_book_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('save_book_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.books.first.status, BookStatus.finished);
      expect(state.books.first.finishedAt, isNotNull);
    });
  });
}
