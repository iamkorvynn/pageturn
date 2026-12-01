import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/book_query.dart';
import 'package:pageturn/widgets/library_filter_bar.dart';

void main() {
  testWidgets('LibraryFilterBar emits search, status, and sort changes', (
    tester,
  ) async {
    final controller = TextEditingController();
    var query = '';
    BookStatus? filter;
    var sort = BookSortOption.recentlyUpdated;

    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(12),
                child: LibraryFilterBar(
                  searchController: controller,
                  searchQuery: query,
                  statusFilter: filter,
                  sortBy: sort,
                  onSearchChanged: (v) => setState(() => query = v),
                  onStatusChanged: (s) => setState(() => filter = s),
                  onSortChanged: (o) => setState(() => sort = o),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'tolkien');
    await tester.pump();
    expect(query, 'tolkien');

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(query, '');

    await tester.tap(find.text('Reading'));
    await tester.pump();
    expect(filter, BookStatus.reading);

    await tester.tap(find.byTooltip('Sort books'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Title'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(sort, BookSortOption.title);

    controller.dispose();
  });
}
