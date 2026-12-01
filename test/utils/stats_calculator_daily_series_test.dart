import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/utils/stats_calculator.dart';

void main() {
  ReadingSession sessionOn(DateTime localDt, int pages) {
    final millis = localDt.toUtc().millisecondsSinceEpoch;
    return ReadingSession(
      bookId: 1,
      sessionDate: millis,
      pagesRead: pages,
      createdAt: millis,
    );
  }

  group('StatsCalculator daily series and 30-day average', () {
    final now = DateTime(2026, 12, 1, 16, 0);

    test('buildDailySeries marks goalMet strictly at >= dailyGoal and > 0', () {
      final map = {
        DateTime(2026, 11, 29): 19,
        DateTime(2026, 11, 30): 20,
        DateTime(2026, 12, 1): 0,
      };
      final series = StatsCalculator.buildDailySeries(
        map,
        days: 7,
        dailyGoal: 20,
        now: now,
      );
      expect(series.length, 7);
      expect(
        series.firstWhere((e) => e.date == DateTime(2026, 11, 29)).goalMet,
        isFalse,
      );
      expect(
        series.firstWhere((e) => e.date == DateTime(2026, 11, 30)).goalMet,
        isTrue,
      );
      expect(
        series.firstWhere((e) => e.date == DateTime(2026, 12, 1)).goalMet,
        isFalse,
      );
    });

    test('30-day average excludes sessions older than 30 days', () {
      final sessions = [
        // 30th day back from Dec 1 is Nov 2
        sessionOn(DateTime(2026, 11, 1, 12), 500), // outside 30-day window
        sessionOn(DateTime(2026, 11, 2, 12), 30), // inside 30-day window
        sessionOn(DateTime(2026, 12, 1, 12), 30), // today
      ];
      final stats = StatsCalculator.compute(
        books: const [],
        sessions: sessions,
        dailyPageGoal: 20,
        now: now,
      );
      expect(stats.totalPagesRead, 560);
      expect(stats.averagePagesLast30Days, closeTo(60 / 30, 0.0001));
    });

    test('clamps dailyPageGoal below 1 to 1 in compute', () {
      final stats = StatsCalculator.compute(
        books: const [],
        sessions: [sessionOn(DateTime(2026, 12, 1, 10), 1)],
        dailyPageGoal: 0,
        now: now,
      );
      expect(stats.dailyGoal, 1);
      expect(stats.goalReachedToday, isTrue);
    });
  });
}
