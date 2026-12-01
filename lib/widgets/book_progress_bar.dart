import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

/// Displays a book's reading progress bar, page ratio, and percentage.
class BookProgressBar extends StatelessWidget {
  const BookProgressBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    this.isFinished = false,
  });

  final int currentPage;
  final int totalPages;
  final bool isFinished;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final custom = Theme.of(context).extension<PageTurnColors>();
    final displayTotal = totalPages < 0 ? 0 : totalPages;
    final safeTotal = totalPages <= 0 ? 1 : totalPages;
    final safeCurrent = currentPage.clamp(0, displayTotal);
    final progress = totalPages <= 0
        ? 0.0
        : (safeCurrent / safeTotal).clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final barColor = (isFinished || percent == 100)
        ? (custom?.goalReached ?? scheme.secondary)
        : scheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: scheme.surfaceContainerHighest,
            color: barColor,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$safeCurrent / $displayTotal pages',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: custom?.inkMuted ?? scheme.onSurfaceVariant,
              ),
            ),
            Text(
              '$percent%',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: barColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
