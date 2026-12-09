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
        ? (custom?.goalReached ?? scheme.primary)
        : scheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                '$safeCurrent / $displayTotal pages',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: custom?.inkMuted ?? scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '$percent%',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: barColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: scheme.surfaceContainerHighest,
            color: barColor,
          ),
        ),
      ],
    );
  }
}
