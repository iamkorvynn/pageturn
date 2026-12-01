import 'package:material_ui/material_ui.dart';

/// Displays a 1–5 star rating and optionally allows tapping to select/clear.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.onChanged,
    this.iconSize = 20,
  });

  final int? rating;
  final ValueChanged<int?>? onChanged;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeColor = scheme.tertiary;
    final inactiveColor = scheme.outline;
    final current = rating ?? 0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 1; star <= 5; star++)
          if (onChanged == null)
            Padding(
              padding: const EdgeInsets.only(right: 2),
              child: Icon(
                star <= current ? Icons.star : Icons.star_border,
                size: iconSize,
                color: star <= current ? activeColor : inactiveColor,
              ),
            )
          else
            IconButton(
              key: ValueKey<String>('rating_star_$star'),
              onPressed: () {
                onChanged!(current == star ? null : star);
              },
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              tooltip: 'Rate $star star${star == 1 ? '' : 's'}',
              icon: Icon(
                star <= current ? Icons.star : Icons.star_border,
                size: iconSize,
                color: star <= current ? activeColor : inactiveColor,
              ),
            ),
      ],
    );
  }
}
