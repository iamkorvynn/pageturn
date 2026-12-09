import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/reading_stats.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/date_utils_helper.dart';

/// Responsive bar chart showing pages read per day across 7 or 30 days.
/// Days meeting or exceeding the daily goal are highlighted in warm amber.
class PagesPerDayChart extends StatelessWidget {
  const PagesPerDayChart({
    super.key,
    required this.entries,
    required this.dailyGoal,
  });

  final List<DailyPagesEntry> entries;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final custom = Theme.of(context).extension<PageTurnColors>();
    final safeGoal = dailyGoal < 1 ? 1 : dailyGoal;
    final goalMetColor = custom?.streakAccent ?? scheme.secondary;
    final readingColor = custom?.goalReached ?? scheme.primary;

    var maxPages = safeGoal;
    for (final e in entries) {
      if (e.pagesRead > maxPages) maxPages = e.pagesRead;
    }
    final chartMax = math.max(maxPages, 1);

    const chartHeight = 144.0;
    final goalFraction = (safeGoal / chartMax).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: chartHeight,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: (goalFraction * chartHeight).clamp(
                  0.0,
                  chartHeight - 2.0,
                ),
                child: Container(
                  height: 1.5,
                  color: goalMetColor.withValues(alpha: 0.45),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final entry in entries)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: entries.length <= 10 ? 5 : 1.5,
                        ),
                        child: Tooltip(
                          message:
                              '${DateUtilsHelper.formatMonthDay(entry.date)}: ${entry.pagesRead} pp',
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: entry.pagesRead <= 0
                                  ? 0.04
                                  : (entry.pagesRead / chartMax).clamp(
                                      0.08,
                                      1.0,
                                    ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: entry.pagesRead <= 0
                                      ? scheme.surfaceContainerHighest
                                      : (entry.goalMet
                                            ? goalMetColor
                                            : readingColor),
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(
                                      entries.length <= 10 ? 8 : 4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (entries.isNotEmpty)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateUtilsHelper.formatMonthDay(entries.first.date),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: custom?.inkMuted ?? scheme.onSurfaceVariant,
                ),
              ),
              Text(
                'Goal: $safeGoal pp/day',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: goalMetColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                DateUtilsHelper.formatMonthDay(entries.last.date),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: custom?.inkMuted ?? scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
