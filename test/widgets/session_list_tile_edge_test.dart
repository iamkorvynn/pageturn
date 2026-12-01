import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/date_utils_helper.dart';
import 'package:pageturn/widgets/session_list_tile.dart';

void main() {
  group('SessionListTile edge cases', () {
    testWidgets('omits note text when note is null or whitespace-only', (tester) async {
      final millis = DateUtilsHelper.toUtcMillisForLocalDate(
        DateTime(2026, 12, 1),
      );
      final session = ReadingSession(
        id: 1,
        bookId: 1,
        sessionDate: millis,
        pagesRead: 18,
        note: '   ',
        createdAt: millis,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: Scaffold(
            body: SessionListTile(
              session: session,
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );
      expect(find.text('+18 pp'), findsOneWidget);
      expect(find.text('   '), findsNothing);
    });

    testWidgets('renders note and actions in Warm Ink dark theme', (tester) async {
      final millis = DateUtilsHelper.toUtcMillisForLocalDate(
        DateTime(2026, 12, 1),
      );
      final session = ReadingSession(
        id: 2,
        bookId: 1,
        sessionDate: millis,
        pagesRead: 33,
        note: 'Evening chapter',
        createdAt: millis,
      );
      var edited = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: Scaffold(
            body: SessionListTile(
              session: session,
              onEdit: () => edited = true,
              onDelete: () {},
            ),
          ),
        ),
      );
      expect(find.text('Evening chapter'), findsOneWidget);
      await tester.tap(find.byTooltip('Edit session'));
      expect(edited, isTrue);
    });
  });
}
