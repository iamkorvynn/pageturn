import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/utils/book_query.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('AppState.clearAllData', () {
    test('resets books, sessions, settings, filters, stats, streak, and reminders', () async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 12, 0),
      );
      final state = setup.state;

      final b = await state.addBook(
        title: 'Clean Slate',
        author: 'Author',
        totalPages: 200,
      );
      await state.logSession(
        bookId: b.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 30,
      );
      await state.updateDailyPageGoal(50);
      await state.updateThemePreference(AppThemePreference.dark);
      await state.setReminderEnabled(true);
      state.setSearchQuery('clean');
      state.setStatusFilter(BookStatus.reading);
      state.setSortBy(BookSortOption.progress);

      await state.clearAllData();

      expect(state.books, isEmpty);
      expect(state.sessions, isEmpty);
      expect(state.settings, const AppSettings());
      expect(state.searchQuery, isEmpty);
      expect(state.statusFilter, isNull);
      expect(state.sortBy, BookSortOption.recentlyUpdated);
      expect(state.stats.totalPagesRead, 0);
      expect(state.streak.currentStreak, 0);
      expect(setup.notifications.cancelledIds, isNotEmpty);
    });
  });
}
