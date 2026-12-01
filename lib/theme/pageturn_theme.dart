import 'package:material_ui/material_ui.dart';

/// Semantic theme extension tokens for PageTurn's paper-and-ink palette.
class PageTurnColors extends ThemeExtension<PageTurnColors> {
  const PageTurnColors({
    required this.paperCard,
    required this.inkMuted,
    required this.goalReached,
    required this.streakAccent,
    required this.calendarMissed,
  });

  final Color paperCard;
  final Color inkMuted;
  final Color goalReached;
  final Color streakAccent;
  final Color calendarMissed;

  static const PageTurnColors light = PageTurnColors(
    paperCard: Color(0xFFFDFBF6),
    inkMuted: Color(0xFF6B6054),
    goalReached: Color(0xFF3B6E4C),
    streakAccent: Color(0xFFB86B2B),
    calendarMissed: Color(0xFFE9E0D2),
  );

  static const PageTurnColors dark = PageTurnColors(
    paperCard: Color(0xFF241F1A),
    inkMuted: Color(0xFFB3A697),
    goalReached: Color(0xFF7BB88D),
    streakAccent: Color(0xFFE69D5E),
    calendarMissed: Color(0xFF332C24),
  );

  @override
  PageTurnColors copyWith({
    Color? paperCard,
    Color? inkMuted,
    Color? goalReached,
    Color? streakAccent,
    Color? calendarMissed,
  }) {
    return PageTurnColors(
      paperCard: paperCard ?? this.paperCard,
      inkMuted: inkMuted ?? this.inkMuted,
      goalReached: goalReached ?? this.goalReached,
      streakAccent: streakAccent ?? this.streakAccent,
      calendarMissed: calendarMissed ?? this.calendarMissed,
    );
  }

  @override
  PageTurnColors lerp(ThemeExtension<PageTurnColors>? other, double t) {
    if (other is! PageTurnColors) return this;
    return PageTurnColors(
      paperCard: Color.lerp(paperCard, other.paperCard, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      goalReached: Color.lerp(goalReached, other.goalReached, t)!,
      streakAccent: Color.lerp(streakAccent, other.streakAccent, t)!,
      calendarMissed: Color.lerp(calendarMissed, other.calendarMissed, t)!,
    );
  }
}

/// Material 3 light ("Warm Paper") and dark ("Warm Ink") themes for PageTurn.
class PageTurnTheme {
  PageTurnTheme._();

  static const Color _lightBackground = Color(0xFFF7F2E7);
  static const Color _lightSurface = Color(0xFFFDFBF6);
  static const Color _lightSurfaceContainer = Color(0xFFEFE7D8);
  static const Color _lightPrimary = Color(0xFF7D3C25);
  static const Color _lightSecondary = Color(0xFF47664F);
  static const Color _lightInk = Color(0xFF1F1A15);
  static const Color _lightOutline = Color(0xFFD4C9B8);

  static const Color _darkBackground = Color(0xFF171310);
  static const Color _darkSurface = Color(0xFF211C17);
  static const Color _darkSurfaceContainer = Color(0xFF2C251F);
  static const Color _darkPrimary = Color(0xFFE29E79);
  static const Color _darkSecondary = Color(0xFF93BC9D);
  static const Color _darkInk = Color(0xFFEDE5D8);
  static const Color _darkOutline = Color(0xFF483E34);

  /// Warm Paper light theme.
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: _lightPrimary,
      onPrimary: Color(0xFFFFFBF6),
      primaryContainer: Color(0xFFF5DDD1),
      onPrimaryContainer: Color(0xFF3E180B),
      secondary: _lightSecondary,
      onSecondary: Color(0xFFFDFCF9),
      secondaryContainer: Color(0xFFD7E8DA),
      onSecondaryContainer: Color(0xFF172D1D),
      tertiary: Color(0xFFB57B32),
      onTertiary: Color(0xFFFFFBF6),
      tertiaryContainer: Color(0xFFF5E3C6),
      onTertiaryContainer: Color(0xFF3A2408),
      error: Color(0xFFB3261E),
      onError: Color(0xFFFFFFFF),
      surface: _lightSurface,
      onSurface: _lightInk,
      surfaceContainerHighest: _lightSurfaceContainer,
      onSurfaceVariant: Color(0xFF5A5045),
      outline: _lightOutline,
      outlineVariant: Color(0xFFE4DBCC),
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBackground: _lightBackground,
      extension: PageTurnColors.light,
    );
  }

  /// Warm Ink dark theme.
  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _darkPrimary,
      onPrimary: Color(0xFF3B180A),
      primaryContainer: Color(0xFF5B2B19),
      onPrimaryContainer: Color(0xFFF7E0D3),
      secondary: _darkSecondary,
      onSecondary: Color(0xFF132718),
      secondaryContainer: Color(0xFF2A4431),
      onSecondaryContainer: Color(0xFFD3E7D7),
      tertiary: Color(0xFFE5AE67),
      onTertiary: Color(0xFF332005),
      tertiaryContainer: Color(0xFF533A16),
      onTertiaryContainer: Color(0xFFF7E2C2),
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF601410),
      surface: _darkSurface,
      onSurface: _darkInk,
      surfaceContainerHighest: _darkSurfaceContainer,
      onSurfaceVariant: Color(0xFFC5B9A8),
      outline: _darkOutline,
      outlineVariant: Color(0xFF383028),
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBackground: _darkBackground,
      extension: PageTurnColors.dark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color scaffoldBackground,
    required PageTurnColors extension,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBackground,
      extensions: <ThemeExtension<dynamic>>[extension],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: extension.paperCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}
