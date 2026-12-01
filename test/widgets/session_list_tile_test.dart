import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/date_utils_helper.dart';
import 'package:pageturn/widgets/session_list_tile.dart';

void main() {
  testWidgets('SessionListTile displays pages, date, note and invokes callbacks', (
    tester,
  ) async {
    var edited = false;
    var deleted = false;
    final millis = DateUtilsHelper.toUtcMillisForLocalDate(
      DateTime(2026, 12, 1),
    );
    final session = ReadingSession(
      id: 1,
      bookId: 1,
      sessionDate: millis,
      pagesRead: 32,
      note: 'Finished part two',
      createdAt: millis,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: Scaffold(
          body: SessionListTile(
            session: session,
            onEdit: () => edited = true,
            onDelete: () => deleted = true,
          ),
        ),
      ),
    );

    expect(find.text('+32 pp'), findsOneWidget);
    expect(find.text('Finished part two'), findsOneWidget);
    expect(
      find.text(DateUtilsHelper.formatShortDate(millis)),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Edit session'));
    await tester.pump();
    expect(edited, isTrue);

    await tester.tap(find.byTooltip('Delete session'));
    await tester.pump();
    expect(deleted, isTrue);
  });
}
