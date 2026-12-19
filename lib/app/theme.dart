import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The "Fresh Market" design system shared with the website.
abstract final class AppTheme {
  /// Deep green used for headers, text and primary actions.
  static const Color brandGreen = Color(0xFF103D2C);

  /// Lime accent used for highlights, the discount badge and selected chips.
  static const Color brandLime = Color(0xFFD5F65B);

  /// The page background: a warm off-white that lets white cards sit forward.
  static const Color page = Color(0xFFF7F6F1);

  /// Ink used for body text, a touch softer than pure black.
  static const Color ink = Color(0xFF1B2A24);

  /// Muted text: categories, secondary labels.
  static const Color muted = Color(0xFF6B7A72);

  /// Arabic-first UI face, bundled so no device has to download it.
  static const String fontFamily = 'Tajawal';

  /// Builds the app's light theme.
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: brandGreen,
      primary: brandGreen,
      secondary: brandLime,
      surface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: brandGreen,
    );
    final base = Typography.material2021().black.apply(
      fontFamily: fontFamily,
      bodyColor: ink,
      displayColor: ink,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: fontFamily,
      // Arabic, Persian and Urdu keep a Naskh fallback for the glyphs Tajawal
      // does not cover, and for devices with no good Arabic system font.
      fontFamilyFallback: const ['NotoSansLatin', 'NotoNaskhArabic'],
      scaffoldBackgroundColor: page,
      textTheme: base.copyWith(
        displaySmall: base.displaySmall?.copyWith(fontWeight: FontWeight.w700, height: 1.15),
        headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
        headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
        titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
        titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600, height: 1.3),
        titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w500, height: 1.35),
        bodyMedium: base.bodyMedium?.copyWith(height: 1.45),
        bodySmall: base.bodySmall?.copyWith(height: 1.4, color: muted),
        labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: brandGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: Radii.card),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: brandLime,
        side: BorderSide(color: Color(0xFFE3E1D8)),
        labelStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: Radii.pill),
        padding: EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.xs),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: Insets.lg, vertical: Insets.md),
        hintStyle: TextStyle(fontFamily: fontFamily, color: muted),
        border: OutlineInputBorder(
          borderRadius: Radii.card,
          borderSide: BorderSide(color: Color(0xFFE3E1D8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: Radii.card,
          borderSide: BorderSide(color: Color(0xFFE3E1D8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Radii.card,
          borderSide: BorderSide(color: brandGreen, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brandGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: const RoundedRectangleBorder(borderRadius: Radii.card),
          textStyle: const TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: page,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
        ),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFFEDEBE3), thickness: 1, space: 1),
    );
  }
}
