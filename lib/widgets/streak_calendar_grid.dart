import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/streak_info.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/date_utils_helper.dart';

/// Multi-week Monday-to-Sunday calendar grid marking days read vs days missed.
class StreakCalendarGrid extends StatelessWidget {
  const StreakCalendarGrid({super.key, required this.days});

  final List<CalendarDayEntry> days;

  static const List<String> _weekdayHeaders = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final custom = Theme.of(context).extension<PageTurnColors>();
    final readColor = scheme.primary;
    final goalColor = custom?.streakAccent ?? scheme.secondary;
    final missedColor =
        custom?.calendarMissed ?? scheme.surfaceContainerHighest;

    final weeks = <List<CalendarDayEntry>>[];
    for (var i = 0; i < days.length; i += 7) {
      weeks.add(days.sublist(i, (i + 7).clamp(0, days.length)));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Weeks',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final label in _weekdayHeaders)
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: custom?.inkMuted ?? scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            for (final week in weeks)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    for (final entry in week)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _CalendarCell(
                            entry: entry,
                            readColor: readColor,
                            goalColor: goalColor,
                            missedColor: missedColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _LegendItem(color: goalColor, label: 'Goal met'),
                _LegendItem(color: readColor, label: 'Read'),
                _LegendItem(color: missedColor, label: 'Missed'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarCell extends StatelessWidget {
  const _CalendarCell({
    required this.entry,
    required this.readColor,
    required this.goalColor,
    required this.missedColor,
  });

  final CalendarDayEntry entry;
  final Color readColor;
  final Color goalColor;
  final Color missedColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color bgColor;
    final Color textColor;

    if (entry.isFuture) {
      bgColor = Colors.transparent;
      textColor = scheme.onSurface.withValues(alpha: 0.25);
    } else if (entry.goalMet) {
      bgColor = goalColor;
      textColor = scheme.onPrimary;
    } else if (entry.hasSession) {
      bgColor = readColor;
      textColor = scheme.onPrimary;
    } else {
      bgColor = missedColor;
      textColor = scheme.onSurfaceVariant;
    }

    final tooltip = entry.isFuture
        ? DateUtilsHelper.formatMonthDay(entry.date)
        : '${DateUtilsHelper.formatMonthDay(entry.date)}: ${entry.pagesRead} pages';

    return Tooltip(
      message: tooltip,
      child: Semantics(
        label: tooltip,
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
              border: entry.isToday
                  ? Border.all(color: scheme.onSurface, width: 2)
                  : (entry.isFuture
                        ? Border.all(
                            color: scheme.outlineVariant.withValues(alpha: 0.5),
                          )
                        : null),
            ),
            child: Center(
              child: Text(
                '${entry.date.day}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: textColor,
                  fontWeight: entry.isToday || entry.hasSession
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
