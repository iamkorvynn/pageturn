import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/cover_palette.dart';

/// Compact stylized book cover badge displaying the book's spine color and
/// title initial.
class BookCoverBadge extends StatelessWidget {
  const BookCoverBadge({
    super.key,
    required this.title,
    this.coverColor,
    this.width = 44,
    this.height = 60,
  });

  final String title;
  final int? coverColor;
  final double width;
  final double height;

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

    return Semantics(
      label: 'Book cover (${CoverPalette.labelForColor(coverColor)})',
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: fgColor.withValues(alpha: 0.16),
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 5,
              top: 4,
              bottom: 4,
              child: Container(
                width: 2,
                decoration: BoxDecoration(
                  color: fgColor.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
            Center(
              child: Text(
                initial,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
