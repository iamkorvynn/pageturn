import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/streak_info.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

/// Displays current reading streak, longest streak, and today's read state.
class StreakSummaryCard extends StatelessWidget {
  const StreakSummaryCard({super.key, required this.streak});

  final StreakInfo streak;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final custom = Theme.of(context).extension<PageTurnColors>();
    final streakColor = custom?.streakAccent ?? scheme.tertiary;
    final goalColor = custom?.goalReached ?? scheme.secondary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  color: streakColor,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  'Reading Streaks',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: (streak.readToday ? goalColor : scheme.outline)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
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
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: custom?.inkMuted ?? Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
