import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/book_query.dart';
import 'package:pageturn/widgets/library_filter_bar.dart';

void main() {
  group('LibraryFilterBar edge cases', () {
    testWidgets('toggling active status chip resets filter to null and sort menu updates', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      BookStatus? status = BookStatus.reading;
      BookSortOption sort = BookSortOption.recentlyUpdated;

      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => LibraryFilterBar(
                searchController: controller,
                searchQuery: controller.text,
                statusFilter: status,
                sortBy: sort,
                onSearchChanged: (_) => setState(() {}),
                onStatusChanged: (next) => setState(() => status = next),
                onSortChanged: (next) => setState(() => sort = next),
              ),
            ),
          ),
        ),
      );

      expect(find.byTooltip('Clear search'), findsNothing);
      await tester.tap(find.text('Reading'));
      await tester.pump();
      expect(status, isNull);

      await tester.tap(find.byTooltip('Sort books'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Progress'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(sort, BookSortOption.progress);
    });
  });
}
