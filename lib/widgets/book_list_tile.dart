import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/book_cover_badge.dart';
import 'package:pageturn/widgets/book_progress_bar.dart';
import 'package:pageturn/widgets/rating_stars.dart';
import 'package:pageturn/widgets/status_badge.dart';

/// Card displaying a library [Book] with cover, status, rating, and progress.
class BookListTile extends StatelessWidget {
  const BookListTile({
    super.key,
    required this.book,
    required this.onTap,
    this.onQuickLog,
  });

  final Book book;
  final VoidCallback onTap;
  final VoidCallback? onQuickLog;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final custom = Theme.of(context).extension<PageTurnColors>();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCoverBadge(title: book.title, coverColor: book.coverColor),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                book.author,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color:
                                          custom?.inkMuted ??
                                          scheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        if (onQuickLog != null)
                          IconButton(
                            onPressed: onQuickLog,
                            tooltip: 'Log reading session',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.add_circle_outline,
                              color: scheme.primary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(status: book.status),
                        if (book.rating != null)
                          RatingStars(rating: book.rating, iconSize: 15),
                      ],
                    ),
                    const SizedBox(height: 10),
                    BookProgressBar(
                      currentPage: book.currentPage,
                      totalPages: book.totalPages,
                      isFinished: book.isFinished,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
