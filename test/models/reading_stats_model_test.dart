import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/reading_stats.dart';

void main() {
  group('ReadingStats and DailyPagesEntry', () {
    test('ReadingStats.empty initializes safe defaults', () {
      expect(ReadingStats.empty.totalPagesRead, 0);
      expect(ReadingStats.empty.booksFinished, 0);
      expect(ReadingStats.empty.booksCurrentlyReading, 0);
      expect(ReadingStats.empty.averagePagesLast30Days, 0);
      expect(ReadingStats.empty.averageDaysToFinish, isNull);
      expect(ReadingStats.empty.mostReadAuthor, isNull);
      expect(ReadingStats.empty.mostReadAuthorPages, 0);
      expect(ReadingStats.empty.pagesToday, 0);
      expect(ReadingStats.empty.dailyGoal, 20);
      expect(ReadingStats.empty.goalReachedToday, isFalse);
      expect(ReadingStats.empty.dailySeries7, isEmpty);
      expect(ReadingStats.empty.dailySeries30, isEmpty);
    });

    test('DailyPagesEntry preserves date, pagesRead, and goalMet', () {
      final entry = DailyPagesEntry(
        date: DateTime(2026, 12, 1),
        pagesRead: 19,
        goalMet: false,
      );
      expect(entry.date, DateTime(2026, 12, 1));
      expect(entry.pagesRead, 19);
      expect(entry.goalMet, isFalse);
    });
  });
}
