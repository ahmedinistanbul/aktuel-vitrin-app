import 'package:material_ui/material_ui.dart';

/// The "Fresh Market" palette shared with the website.
abstract final class AppTheme {
  /// Deep green used for headers and primary actions.
  static const Color brandGreen = Color(0xFF103D2C);

  /// Lime accent used for highlights and the discount badge.
  static const Color brandLime = Color(0xFFD5F65B);

  /// Builds the app's light theme.
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: brandGreen,
      primary: brandGreen,
      secondary: brandLime,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      // Arabic, Persian and Urdu fall back to a bundled Naskh face so Android 6-8
      // devices without a good Arabic system font still render correctly.
      fontFamilyFallback: const ['NotoNaskhArabic'],
      scaffoldBackgroundColor: const Color(0xFFFAF6F0),
      appBarTheme: const AppBarTheme(
        backgroundColor: brandGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
