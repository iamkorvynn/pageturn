import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/utils/date_utils_helper.dart';

void main() {
  group('DateUtilsHelper formatting and bounds', () {
    test('formatTimeOfDay clamps out-of-range hour and minute', () {
      expect(DateUtilsHelper.formatTimeOfDay(-5, -10), isNotEmpty);
      expect(DateUtilsHelper.formatTimeOfDay(29, 75), isNotEmpty);
      expect(
        DateUtilsHelper.formatTimeOfDay(-1, 0),
        DateUtilsHelper.formatTimeOfDay(0, 0),
      );
      expect(
        DateUtilsHelper.formatTimeOfDay(25, 90),
        DateUtilsHelper.formatTimeOfDay(23, 59),
      );
    });

    test('formatMonthDay and formatWeekdayShort format expected components', () {
      final tuesday = DateTime(2026, 12, 1);
      expect(DateUtilsHelper.formatMonthDay(tuesday), 'Dec 1');
      expect(DateUtilsHelper.formatWeekdayShort(tuesday), 'Tue');
    });

    test('toUtcMillis converts local DateTime to UTC epoch millis', () {
      final dt = DateTime(2026, 12, 1, 10, 30);
      final millis = DateUtilsHelper.toUtcMillis(dt);
      expect(millis, dt.toUtc().millisecondsSinceEpoch);
    });
  });
}
