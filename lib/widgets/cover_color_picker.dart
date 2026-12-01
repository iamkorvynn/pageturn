import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/cover_palette.dart';

/// Swatch picker for choosing an optional book cover color.
class CoverColorPicker extends StatelessWidget {
  const CoverColorPicker({
    super.key,
    required this.selectedColor,
    required this.onChanged,
  });

  final int? selectedColor;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _SwatchButton(
          key: const ValueKey<String>('cover_color_none'),
          label: 'Default cover color',
          color: scheme.primaryContainer,
          isSelected: selectedColor == null,
          icon: Icons.format_color_reset_outlined,
          iconColor: scheme.onPrimaryContainer,
          onTap: () => onChanged(null),
        ),
        for (final swatch in CoverPalette.swatches)
          _SwatchButton(
            key: ValueKey<String>('cover_color_${swatch.value}'),
            label: swatch.label,
            color: swatch.color,
            isSelected: selectedColor == swatch.value,
            icon: Icons.check,
            iconColor: CoverPalette.contrastTextColor(swatch.color),
            onTap: () => onChanged(swatch.value),
          ),
      ],
    );
  }
}

class _SwatchButton extends StatelessWidget {
  const _SwatchButton({
    super.key,
    required this.label,
    required this.color,
    required this.isSelected,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool isSelected;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      selected: isSelected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? scheme.onSurface : scheme.outlineVariant,
              width: isSelected ? 2.5 : 1,
            ),
          ),
          child: isSelected ? Icon(icon, size: 18, color: iconColor) : null,
        ),
      ),
    );
  }
}
