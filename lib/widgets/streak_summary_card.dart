import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/streak_info.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

/// Displays current reading streak, longest streak, today's status, and a
/// compact 7-day rhythm strip with warm amber accents.
class StreakSummaryCard extends StatelessWidget {
  const StreakSummaryCard({super.key, required this.streak});

  final StreakInfo streak;

  static const List<String> _dayLetters = <String>[
    'Mo',
    'Tu',
    'We',
    'Th',
    'Fr',
    'Sa',
    'Su',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final custom = Theme.of(context).extension<PageTurnColors>();
    final streakColor = custom?.streakAccent ?? scheme.secondary;
    final goalColor = custom?.goalReached ?? scheme.primary;
    final recent7 = streak.calendarDays.isEmpty
        ? const <CalendarDayEntry>[]
        : streak.calendarDays
              .where((d) => !d.isFuture)
              .toList()
              .reversed
              .take(7)
              .toList()
              .reversed
              .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: streakColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.local_fire_department_rounded,
                    color: streakColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Reading Streaks',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: (streak.readToday ? goalColor : scheme.outline)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    streak.readToday ? 'Logged today' : 'Not logged today',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: streak.readToday
                          ? goalColor
                          : (custom?.inkMuted ?? scheme.onSurfaceVariant),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StreakStatColumn(
                    label: 'Current streak',
                    value:
                        '${streak.currentStreak} ${streak.currentStreak == 1 ? 'day' : 'days'}',
                    color: streakColor,
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: scheme.outlineVariant,
                ),
                Expanded(
                  child: _StreakStatColumn(
                    label: 'Longest streak',
                    value:
                        '${streak.longestStreak} ${streak.longestStreak == 1 ? 'day' : 'days'}',
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
            if (recent7.isNotEmpty) ...[
              const SizedBox(height: 14),
              Divider(height: 1, color: scheme.outlineVariant),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final day in recent7)
                    Column(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: day.hasSession
                                ? streakColor
                                : scheme.surfaceContainerHighest,
                            border: day.isToday
                                ? Border.all(color: streakColor, width: 1.8)
                                : null,
                          ),
                          child: day.hasSession
                              ? Icon(
                                  Icons.check,
                                  size: 15,
                                  color: scheme.onSecondary,
                                )
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _dayLetters[(day.date.weekday - 1).clamp(0, 6)],
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: day.isToday
                                    ? streakColor
                                    : (custom?.inkMuted ??
                                          scheme.onSurfaceVariant),
                                fontWeight: day.isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StreakStatColumn extends StatelessWidget {
  const _StreakStatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final custom = Theme.of(context).extension<PageTurnColors>();
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontFamily: 'serif',
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: custom?.inkMuted ??
                Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
