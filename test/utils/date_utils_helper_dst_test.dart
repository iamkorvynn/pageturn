import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/utils/date_utils_helper.dart';

void main() {
  group('DateUtilsHelper calendar math across boundaries', () {
    test('handles leap year Feb 28 -> Mar 1 accurately (2024 vs 2026)', () {
      expect(
        DateUtilsHelper.calendarDayDifference(
          DateTime(2024, 2, 28),
          DateTime(2024, 3, 1),
        ),
        2,
      );
      expect(
        DateUtilsHelper.calendarDayDifference(
          DateTime(2026, 2, 28),
          DateTime(2026, 3, 1),
        ),
        1,
      );
    });

    test('computes day difference across year boundaries', () {
      expect(
        DateUtilsHelper.calendarDayDifference(
          DateTime(2025, 12, 31, 23, 59),
          DateTime(2026, 1, 2, 0, 1),
        ),
        2,
      );
    });

    test('same calendar day at different hours has zero difference', () {
      expect(
        DateUtilsHelper.calendarDayDifference(
          DateTime(2026, 12, 1, 0, 1),
          DateTime(2026, 12, 1, 23, 59),
        ),
        0,
      );
    });
  });
}
