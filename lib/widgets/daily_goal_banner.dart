import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

/// Deep green Stitch-styled summary banner displaying today's reading progress,
/// goal completion state, and the current streak.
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final safeGoal = dailyGoal < 1 ? 1 : dailyGoal;
    final goalReached = pagesToday >= safeGoal;
    final progress = (pagesToday / safeGoal).clamp(0.0, 1.0);
    final percent = (progress * 100).round();

    final bannerBg = isDark ? scheme.primaryContainer : scheme.primary;
    final bannerFg = isDark ? scheme.onPrimaryContainer : scheme.onPrimary;
    final barFill = isDark
        ? scheme.primary
        : const Color(0xFFB8F0C5);
    final streakBg = bannerFg.withValues(alpha: 0.14);
    final streakIconColor = custom?.streakAccent ?? scheme.secondary;

    return Container(
      decoration: BoxDecoration(
        color: bannerBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: bannerBg.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                goalReached
                    ? Icons.verified_rounded
                    : Icons.auto_stories_outlined,
                color: bannerFg,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  goalReached ? 'Goal reached today!' : "Today's Reading",
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: bannerFg,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: streakBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 14,
                      color: isDark ? streakIconColor : const Color(0xFFFFD39E),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$currentStreak d streak',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: bannerFg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: bannerFg.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$percent%',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: bannerFg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: bannerFg.withValues(alpha: 0.22),
              color: barFill,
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
                    color: bannerFg.withValues(alpha: 0.92),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (onLogPressed != null)
                TextButton.icon(
                  onPressed: onLogPressed,
                  icon: Icon(
                    Icons.add_circle_outline,
                    size: 16,
                    color: bannerFg,
                  ),
                  label: Text(
                    'Log pages',
                    style: TextStyle(
                      color: bannerFg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    backgroundColor: bannerFg.withValues(alpha: 0.14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
