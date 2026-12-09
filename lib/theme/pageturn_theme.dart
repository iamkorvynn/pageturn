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
    paperCard: Color(0xFF28221C),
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

/// Material 3 light ("Bookish Paper") and dark ("Warm Charcoal") themes for PageTurn.
class PageTurnTheme {
  PageTurnTheme._();

  static const Color _lightBackground = Color(0xFFFAF6EE);
  static const Color _lightSurface = Color(0xFFFDFBF6);
  static const Color _lightSurfaceContainer = Color(0xFFF1EADF);
  static const Color _lightPrimary = Color(0xFF3B6E4C);
  static const Color _lightSecondary = Color(0xFFB86B2B);
  static const Color _lightInk = Color(0xFF1F1B16);
  static const Color _lightOutline = Color(0xFFD4C9B8);

  static const Color _darkBackground = Color(0xFF1F1B16);
  static const Color _darkSurface = Color(0xFF28221C);
  static const Color _darkSurfaceContainer = Color(0xFF332C24);
  static const Color _darkPrimary = Color(0xFF7BB88D);
  static const Color _darkSecondary = Color(0xFFE69D5E);
  static const Color _darkInk = Color(0xFFFAF6EE);
  static const Color _darkOutline = Color(0xFF4A4036);

  /// Bookish Paper light theme matching the Stitch design system.
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: _lightPrimary,
      onPrimary: Color(0xFFFAF6EE),
      primaryContainer: Color(0xFFD9EBDD),
      onPrimaryContainer: Color(0xFF1C452A),
      secondary: _lightSecondary,
      onSecondary: Color(0xFFFAF6EE),
      secondaryContainer: Color(0xFFF6E2CE),
      onSecondaryContainer: Color(0xFF5D320C),
      tertiary: _lightSecondary,
      onTertiary: Color(0xFFFAF6EE),
      tertiaryContainer: Color(0xFFF6E2CE),
      onTertiaryContainer: Color(0xFF5D320C),
      error: Color(0xFFB3261E),
      onError: Color(0xFFFFFFFF),
      surface: _lightSurface,
      onSurface: _lightInk,
      surfaceContainerHighest: _lightSurfaceContainer,
      onSurfaceVariant: Color(0xFF6B6054),
      outline: _lightOutline,
      outlineVariant: Color(0xFFE4DBCC),
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBackground: _lightBackground,
      extension: PageTurnColors.light,
    );
  }

  /// Warm Charcoal dark theme.
  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _darkPrimary,
      onPrimary: Color(0xFF132718),
      primaryContainer: Color(0xFF274531),
      onPrimaryContainer: Color(0xFFD3EAD9),
      secondary: _darkSecondary,
      onSecondary: Color(0xFF331C06),
      secondaryContainer: Color(0xFF4E3114),
      onSecondaryContainer: Color(0xFFF9DFC5),
      tertiary: _darkSecondary,
      onTertiary: Color(0xFF331C06),
      tertiaryContainer: Color(0xFF4E3114),
      onTertiaryContainer: Color(0xFFF9DFC5),
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF601410),
      surface: _darkSurface,
      onSurface: _darkInk,
      surfaceContainerHighest: _darkSurfaceContainer,
      onSurfaceVariant: Color(0xFFB3A697),
      outline: _darkOutline,
      outlineVariant: Color(0xFF3D342B),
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
    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBackground,
    );
    final baseText = baseTheme.textTheme;
    final serifDisplay = baseText.copyWith(
      displayLarge: baseText.displayLarge?.copyWith(fontFamily: 'serif'),
      displayMedium: baseText.displayMedium?.copyWith(fontFamily: 'serif'),
      displaySmall: baseText.displaySmall?.copyWith(fontFamily: 'serif'),
      headlineLarge: baseText.headlineLarge?.copyWith(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
      ),
    );

    return baseTheme.copyWith(
      textTheme: serifDisplay,
      extensions: <ThemeExtension<dynamic>>[extension],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: serifDisplay.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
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
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primary,
        labelStyle: baseText.labelMedium?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: baseText.labelMedium?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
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
        backgroundColor: extension.paperCard,
        indicatorColor: scheme.primary,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: scheme.onPrimary);
          }
          return IconThemeData(color: extension.inkMuted);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }
          return TextStyle(
            color: extension.inkMuted,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          );
        }),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}
