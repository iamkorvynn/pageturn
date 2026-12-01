import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

/// Top summary banner displaying today's reading progress against the daily
/// page goal, the "Goal reached today" state, and the current streak.
class DailyGoalBanner extends StatelessWidget {
  const DailyGoalBanner({
    super.key,
    required this.pagesToday,
    required this.dailyGoal,
    required this.currentStreak,
    this.onLogPressed,
  });

  final int pagesToday;
  final int dailyGoal;
  final int currentStreak;
  final VoidCallback? onLogPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final custom = Theme.of(context).extension<PageTurnColors>();
    final safeGoal = dailyGoal < 1 ? 1 : dailyGoal;
    final goalReached = pagesToday >= safeGoal;
    final progress = (pagesToday / safeGoal).clamp(0.0, 1.0);
    final accent = goalReached
        ? (custom?.goalReached ?? scheme.secondary)
        : scheme.primary;
    final streakColor = custom?.streakAccent ?? scheme.tertiary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  goalReached ? Icons.verified_rounded : Icons.today_outlined,
                  color: accent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    goalReached ? 'Goal reached today!' : "Today's Reading",
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: goalReached ? accent : scheme.onSurface,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: streakColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 15,
                        color: streakColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$currentStreak d streak',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: streakColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: accent,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    goalReached
                        ? '$pagesToday / $safeGoal pages logged'
                        : '$pagesToday / $safeGoal pages (${safeGoal - pagesToday} to go)',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: custom?.inkMuted ?? scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (onLogPressed != null)
                  TextButton.icon(
                    onPressed: onLogPressed,
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('Log pages'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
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
