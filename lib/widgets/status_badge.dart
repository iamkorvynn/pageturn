import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

/// Compact status pill displaying a [BookStatus].
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final BookStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final custom = Theme.of(context).extension<PageTurnColors>();

    final (Color bg, Color fg, IconData icon) = switch (status) {
      BookStatus.wantToRead => (
        scheme.secondaryContainer.withValues(alpha: 0.72),
        scheme.onSecondaryContainer,
        Icons.bookmark_border,
      ),
      BookStatus.reading => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        Icons.menu_book_outlined,
      ),
      BookStatus.finished => (
        (custom?.goalReached ?? scheme.primary).withValues(alpha: 0.14),
        custom?.goalReached ?? scheme.primary,
        Icons.check_circle_outline,
      ),
      BookStatus.didNotFinish => (
        scheme.error.withValues(alpha: 0.12),
        scheme.error,
        Icons.pause_circle_outline,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
