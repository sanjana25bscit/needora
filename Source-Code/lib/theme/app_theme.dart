import "package:material_ui/material_ui.dart";
import "tokens.dart";

/// Needora visual identity: Navy Blue (#0F2942), Teal (#0D9488), clean Slate/White,
/// and high-contrast semantic urgency colors across Light and Dark themes.
class AppTheme {
  static const Color navy = Color(0xFF0F2942);
  static const Color navyDeep = Color(0xFF0A1D30);
  static const Color navySoft = Color(0xFF1A3F63);
  static const Color teal = Color(0xFF0D9488);
  static const Color tealLight = Color(0xFF2DD4BF);
  static const Color seed = navy;

  static const Color _warning = Color(0xFFB45309);
  static const Color _warningContainer = Color(0xFFFEF3C7);
  static const Color _onWarningContainer = Color(0xFF451A03);
  static const Color _success = Color(0xFF047857);
  static const Color _successContainer = Color(0xFFD1FAE5);
  static const Color _onSuccessContainer = Color(0xFF022C22);

  static LinearGradient heroGradient(Brightness b) => b == Brightness.dark
      ? const LinearGradient(
          colors: [Color(0xFF0B2239), Color(0xFF0F4C5C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      : const LinearGradient(
          colors: [navy, Color(0xFF0F5E6B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

  static ColorScheme lightScheme() {
    final base = ColorScheme.fromSeed(
      seedColor: navy,
      brightness: Brightness.light,
    );
    return base.copyWith(
      primary: navy,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFD6E4F2),
      onPrimaryContainer: navyDeep,
      secondary: teal,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFCCFBF1),
      onSecondaryContainer: const Color(0xFF134E4A),
      tertiary: const Color(0xFF3B5B8C),
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFDCE7F9),
      onTertiaryContainer: const Color(0xFF132A4A),
      error: const Color(0xFFDC2626),
      onError: Colors.white,
      errorContainer: const Color(0xFFFEE2E2),
      onErrorContainer: const Color(0xFF7F1D1D),
      surface: const Color(0xFFF6F8FB),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Colors.white,
      surfaceContainer: const Color(0xFFF1F5F9),
      surfaceContainerHigh: const Color(0xFFE7EEF5),
      surfaceContainerHighest: const Color(0xFFDDE6F0),
      outlineVariant: const Color(0xFFD5DFEA),
    );
  }

  static ColorScheme darkScheme() {
    final base = ColorScheme.fromSeed(
      seedColor: teal,
      brightness: Brightness.dark,
    );
    return base.copyWith(
      primary: const Color(0xFF7DD3FC),
      onPrimary: const Color(0xFF082F49),
      primaryContainer: const Color(0xFF133856),
      onPrimaryContainer: const Color(0xFFE0F2FE),
      secondary: tealLight,
      onSecondary: const Color(0xFF042F2E),
      secondaryContainer: const Color(0xFF115E59),
      onSecondaryContainer: const Color(0xFFCCFBF1),
      tertiary: const Color(0xFFA5C4F5),
      onTertiary: const Color(0xFF102A54),
      tertiaryContainer: const Color(0xFF1F3B66),
      onTertiaryContainer: const Color(0xFFDCE7F9),
      error: const Color(0xFFFCA5A5),
      onError: const Color(0xFF450A0A),
      errorContainer: const Color(0xFF7F1D1D),
      onErrorContainer: const Color(0xFFFEE2E2),
      surface: const Color(0xFF0B1622),
      surfaceContainerLowest: const Color(0xFF071019),
      surfaceContainerLow: const Color(0xFF112030),
      surfaceContainer: const Color(0xFF15273A),
      surfaceContainerHigh: const Color(0xFF1B3148),
      surfaceContainerHighest: const Color(0xFF233C56),
      outlineVariant: const Color(0xFF2A435E),
    );
  }

  static TextTheme _textTheme(ColorScheme scheme) {
    return TextTheme(
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: scheme.onSurface, height: 1.2, letterSpacing: -0.4),
      headlineSmall: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: scheme.onSurface, height: 1.25, letterSpacing: -0.3),
      titleLarge: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: scheme.onSurface, height: 1.3),
      titleMedium: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: scheme.onSurface, height: 1.35),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: scheme.onSurface, height: 1.35),
      bodyLarge: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w400, color: scheme.onSurface, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: scheme.onSurface, height: 1.45),
      bodySmall: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400, color: scheme.onSurfaceVariant, height: 1.4),
      labelLarge: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: scheme.onSurface, height: 1.3),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant, height: 1.3),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant, height: 1.25),
    );
  }

  static ThemeData light() => _build(lightScheme());
  static ThemeData dark() => _build(darkScheme());

  static ThemeData _build(ColorScheme scheme) {
    final text = _textTheme(scheme);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.chip),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: text.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.secondaryContainer,
        labelTextStyle: WidgetStatePropertyAll(text.labelSmall),
        height: 68,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.secondaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onSecondaryContainer),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: text.labelMedium?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
        unselectedLabelTextStyle: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
    );
  }

  static Color warning(Brightness b) => b == Brightness.dark ? const Color(0xFFFBBF24) : _warning;
  static Color warningContainer(Brightness b) => b == Brightness.dark ? const Color(0xFF451A03) : _warningContainer;
  static Color onWarningContainer(Brightness b) => b == Brightness.dark ? const Color(0xFFFDE68A) : _onWarningContainer;
  static Color success(Brightness b) => b == Brightness.dark ? const Color(0xFF34D399) : _success;
  static Color successContainer(Brightness b) => b == Brightness.dark ? const Color(0xFF064E3B) : _successContainer;
  static Color onSuccessContainer(Brightness b) => b == Brightness.dark ? const Color(0xFFD1FAE5) : _onSuccessContainer;
}
