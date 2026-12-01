import 'package:material_ui/material_ui.dart';

/// Represents a named book cover color swatch.
class CoverSwatch {
  const CoverSwatch({required this.value, required this.label});

  final int value;
  final String label;

  Color get color => Color(value);
}

/// Curated warm bookbinding cover colors for the library.
class CoverPalette {
  CoverPalette._();

  static const List<CoverSwatch> swatches = <CoverSwatch>[
    CoverSwatch(value: 0xFF8C3B2B, label: 'Terracotta'),
    CoverSwatch(value: 0xFF6B2D38, label: 'Burgundy'),
    CoverSwatch(value: 0xFF3E5C46, label: 'Forest'),
    CoverSwatch(value: 0xFF2D4A5E, label: 'Midnight Ink'),
    CoverSwatch(value: 0xFFB87D32, label: 'Ochre'),
    CoverSwatch(value: 0xFF5D4B6E, label: 'Plum'),
    CoverSwatch(value: 0xFF3E6B6B, label: 'Teal Slate'),
    CoverSwatch(value: 0xFF6B4F3B, label: 'Espresso'),
    CoverSwatch(value: 0xFF9E5A63, label: 'Dusty Rose'),
    CoverSwatch(value: 0xFF6D7F5E, label: 'Sage'),
  ];

  /// Converts a nullable integer color value into a [Color].
  static Color? colorFromValue(int? value) =>
      value == null ? null : Color(value);

  /// Returns a high-contrast foreground color (ivory or dark ink) for [bg].
  static Color contrastTextColor(Color bg) {
    final brightness = ThemeData.estimateBrightnessForColor(bg);
    return brightness == Brightness.dark
        ? const Color(0xFFFAF6EE)
        : const Color(0xFF1F1B16);
  }

  /// Returns an accessible color label for [value], or `'Default'` if unknown.
  static String labelForColor(int? value) {
    if (value == null) return 'Default';
    for (final swatch in swatches) {
      if (swatch.value == value) return swatch.label;
    }
    return 'Custom';
  }
}
