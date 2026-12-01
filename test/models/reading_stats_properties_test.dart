import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/reading_stats.dart';

void main() {
  group('ReadingStats properties', () {
    test('stores populated daily series and nullable metrics accurately', () {
      final series7 = <DailyPagesEntry>[
        DailyPagesEntry(
          date: DateTime(2026, 12, 1),
          pagesRead: 35,
          goalMet: true,
        ),
      ];
      final stats = ReadingStats(
        totalPagesRead: 420,
        booksFinished: 2,
        booksCurrentlyReading: 1,
        averagePagesLast30Days: 14.0,
        averageDaysToFinish: 8.5,
        mostReadAuthor: 'Kazuo Ishiguro',
        mostReadAuthorPages: 300,
        pagesToday: 35,
        dailyGoal: 25,
        goalReachedToday: true,
        dailySeries7: series7,
        dailySeries30: const <DailyPagesEntry>[],
      );

      expect(stats.totalPagesRead, 420);
      expect(stats.booksFinished, 2);
      expect(stats.booksCurrentlyReading, 1);
      expect(stats.averagePagesLast30Days, 14.0);
      expect(stats.averageDaysToFinish, 8.5);
      expect(stats.mostReadAuthor, 'Kazuo Ishiguro');
      expect(stats.mostReadAuthorPages, 300);
      expect(stats.pagesToday, 35);
      expect(stats.dailyGoal, 25);
      expect(stats.goalReachedToday, isTrue);
      expect(stats.dailySeries7, hasLength(1));
      expect(stats.dailySeries30, isEmpty);
    });

    test('DailyPagesEntry distinguishes goalMet false when pagesRead < goal', () {
      final missed = DailyPagesEntry(
        date: DateTime(2026, 11, 30),
        pagesRead: 19,
        goalMet: false,
      );
      expect(missed.pagesRead, 19);
      expect(missed.goalMet, isFalse);
    });
  });
}
