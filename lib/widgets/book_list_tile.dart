import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/theme/cover_palette.dart';
import 'package:pageturn/widgets/book_cover_badge.dart';
import 'package:pageturn/widgets/book_progress_bar.dart';
import 'package:pageturn/widgets/rating_stars.dart';
import 'package:pageturn/widgets/status_badge.dart';

/// Paper-white book card featuring a large tactile hardcover, progress bar,
/// status pill, and optional rating/quick-log button.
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
    final coverBg =
        CoverPalette.colorFromValue(book.coverColor) ?? scheme.primaryContainer;
    final coverFg = book.coverColor != null
        ? CoverPalette.contrastTextColor(coverBg)
        : scheme.onPrimaryContainer;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  BookCoverBadge(
                    title: book.title,
                    author: book.author,
                    coverColor: book.coverColor,
                    width: double.infinity,
                    height: 156,
                    showFullTitle: true,
                    categoryLabel: book.status.label,
                  ),
                  if (onQuickLog != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Material(
                        color: coverFg.withValues(alpha: 0.18),
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: IconButton(
                          onPressed: onQuickLog,
                          tooltip: 'Log reading session',
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.all(6),
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          icon: Icon(Icons.add, size: 18, color: coverFg),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              BookProgressBar(
                currentPage: book.currentPage,
                totalPages: book.totalPages,
                isFinished: book.isFinished,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  StatusBadge(status: book.status),
                  if (book.rating != null)
                    RatingStars(rating: book.rating, iconSize: 13),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
