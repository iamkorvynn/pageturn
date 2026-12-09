import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/cover_palette.dart';

/// Tactile bookbinding cover block displaying the book's spine crease and
/// either its title initial (compact mode) or serif title & author (full mode).
class BookCoverBadge extends StatelessWidget {
  const BookCoverBadge({
    super.key,
    required this.title,
    this.author,
    this.coverColor,
    this.width = 44,
    this.height = 60,
    this.showFullTitle = false,
    this.categoryLabel,
    this.footerLabel,
  });

  final String title;
  final String? author;
  final int? coverColor;
  final double? width;
  final double? height;
  final bool showFullTitle;
  final String? categoryLabel;
  final String? footerLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bgColor =
        CoverPalette.colorFromValue(coverColor) ?? scheme.primaryContainer;
    final fgColor = coverColor != null
        ? CoverPalette.contrastTextColor(bgColor)
        : scheme.onPrimaryContainer;
    final trimmed = title.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    final radius = BorderRadius.only(
      topLeft: Radius.circular(showFullTitle ? 4 : 3),
      bottomLeft: Radius.circular(showFullTitle ? 4 : 3),
      topRight: Radius.circular(showFullTitle ? 12 : 8),
      bottomRight: Radius.circular(showFullTitle ? 12 : 8),
    );

    return Semantics(
      label: 'Book cover (${CoverPalette.labelForColor(coverColor)})',
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: radius,
          border: Border.all(
            color: fgColor.withValues(alpha: 0.16),
          ),
          boxShadow: showFullTitle
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              // Subtle spine shadow & crease on the left edge.
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: showFullTitle ? 12 : 7,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.24),
                        Colors.black.withValues(alpha: 0.06),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: showFullTitle ? 11 : 5,
                top: showFullTitle ? 0 : 4,
                bottom: showFullTitle ? 0 : 4,
                child: Container(
                  width: showFullTitle ? 1.5 : 2,
                  color: fgColor.withValues(alpha: 0.22),
                ),
              ),
              if (showFullTitle)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (categoryLabel != null && categoryLabel!.isNotEmpty)
                        Text(
                          categoryLabel!.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: fgColor.withValues(alpha: 0.78),
                                fontSize: 10,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w600,
                              ),
                        )
                      else
                        Container(
                          width: 24,
                          height: 2,
                          decoration: BoxDecoration(
                            color: fgColor.withValues(alpha: 0.42),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            trimmed.isEmpty ? 'Untitled' : trimmed,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontFamily: 'serif',
                                  color: fgColor,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                          ),
                          if (author != null && author!.trim().isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              author!.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: fgColor.withValues(alpha: 0.88),
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ],
                      ),
                      if (footerLabel != null && footerLabel!.isNotEmpty)
                        Text(
                          footerLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: fgColor.withValues(alpha: 0.7),
                                fontSize: 11,
                              ),
                        ),
                    ],
                  ),
                )
              else
                Center(
                  child: Text(
                    initial,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontFamily: 'serif',
                      color: fgColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
