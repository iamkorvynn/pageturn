import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/utils/book_query.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('AppState query listener deduplication', () {
    test('ignores redundant query, status filter, and sort updates', () async {
      final setup = await createWidgetTestAppState();
      final state = setup.state;
      var notifyCount = 0;
      state.addListener(() => notifyCount++);

      state.setSearchQuery('');
      state.setStatusFilter(null);
      state.setSortBy(BookSortOption.recentlyUpdated);
      expect(notifyCount, 0);

      state.setSearchQuery('dune');
      state.setSearchQuery('dune');
      state.setStatusFilter(BookStatus.reading);
      state.setStatusFilter(BookStatus.reading);
      state.setSortBy(BookSortOption.title);
      state.setSortBy(BookSortOption.title);
      expect(notifyCount, 3);
    });
  });
}
