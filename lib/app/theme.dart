import 'package:aktuel_vitrin_app/app/page_transitions.dart';
import 'package:aktuel_vitrin_app/design/vitrin_tokens.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The "Fresh Market" design system shared with the website.
///
/// Colours and type come from `lib/design/vitrin_tokens.dart` (direction A from
/// the design team); spacing, radii, shadows and motion stay in
/// `lib/ui/design/tokens.dart`. Nothing in a screen types a raw colour or size.
abstract final class AppTheme {
  /// Deep green used for headers, text and primary actions.
  static const Color brandGreen = VitrinColors.green;

  /// Lime accent used for highlights, the discount badge and selected chips.
  static const Color brandLime = VitrinColors.lime;

  /// The page background: a warm off-white that lets white cards sit forward.
  static const Color page = VitrinColors.page;

  /// Ink used for body text, a touch softer than pure black.
  static const Color ink = VitrinColors.ink;

  /// Muted text: categories, secondary labels.
  static const Color muted = VitrinColors.muted;

  /// Arabic-first UI face, bundled so no device has to download it.
  static const String fontFamily = VitrinType.family;

  /// Builds the app's light theme.
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: VitrinColors.green,
      primary: VitrinColors.green,
      secondary: VitrinColors.lime,
      surface: VitrinColors.surface,
      onPrimary: VitrinColors.onGreen,
      onSecondary: VitrinColors.green,
      error: VitrinColors.danger,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: VitrinType.family,
      // Arabic, Persian and Urdu keep a Naskh fallback for the glyphs Tajawal
      // does not cover, and for devices with no good Arabic system font.
      fontFamilyFallback: const ['NotoSansLatin', 'NotoNaskhArabic'],
      scaffoldBackgroundColor: VitrinColors.page,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: VitrinPageTransitionsBuilder(),
          TargetPlatform.iOS: VitrinPageTransitionsBuilder(),
        },
      ),
      textTheme: const TextTheme(
        displaySmall: VitrinType.display,
        headlineMedium: VitrinType.h1,
        headlineSmall: VitrinType.h2,
        titleLarge: VitrinType.h2,
        titleMedium: VitrinType.title,
        titleSmall: VitrinType.bodyStrong,
        bodyMedium: VitrinType.body,
        bodySmall: VitrinType.label,
        labelLarge: VitrinType.bodyStrong,
        labelMedium: VitrinType.badge,
        labelSmall: VitrinType.caption,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: VitrinColors.green,
        foregroundColor: VitrinColors.onGreen,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: VitrinLayout.appBar,
        // The fallback list matters here: an explicit style does not inherit the
        // theme's fallbacks, and without them the Turkish Ş in a store name
        // rendered as a broken glyph in the app bar.
        titleTextStyle: TextStyle(
          fontFamily: VitrinType.family,
          fontFamilyFallback: ['NotoSansLatin', 'NotoNaskhArabic'],
          fontSize: 20,
          height: 1.25,
          fontWeight: FontWeight.w700,
          color: VitrinColors.onGreen,
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: VitrinColors.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: Radii.card),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: VitrinColors.surface,
        selectedColor: VitrinColors.lime,
        side: BorderSide(color: VitrinColors.line),
        labelStyle: TextStyle(fontFamily: VitrinType.family, fontSize: 12, height: 1.4),
        shape: RoundedRectangleBorder(borderRadius: Radii.pill),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: VitrinColors.surface,
        contentPadding: EdgeInsets.symmetric(horizontal: Insets.lg, vertical: Insets.md),
        hintStyle: TextStyle(fontFamily: VitrinType.family, color: VitrinColors.muted),
        border: OutlineInputBorder(
          borderRadius: Radii.card,
          borderSide: BorderSide(color: VitrinColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: Radii.card,
          borderSide: BorderSide(color: VitrinColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Radii.card,
          borderSide: BorderSide(color: VitrinColors.green, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: VitrinColors.green,
          foregroundColor: VitrinColors.onGreen,
          minimumSize: const Size.fromHeight(VitrinLayout.minTap),
          shape: const RoundedRectangleBorder(borderRadius: Radii.card),
          textStyle: const TextStyle(
            fontFamily: VitrinType.family,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: VitrinColors.page,
        modalBarrierColor: VitrinColors.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
        ),
      ),
      dividerTheme: const DividerThemeData(color: VitrinColors.line, thickness: 1, space: 1),
    );
  }
}
