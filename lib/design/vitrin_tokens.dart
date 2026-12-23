import 'package:flutter/painting.dart';

/// Aktüel Vitrin app design tokens — direction A (dense catalogue).
///
/// Drop this file next to the existing `lib/ui/design/tokens.dart` and import
/// it where a screen needs colour, type or a state. It adds what `tokens.dart`
/// does not carry yet: the colour ramp, the type scale, semantic colours and
/// the interaction states. Spacing, radii, shadows and motion stay in
/// `tokens.dart` so there is exactly one scale of each.
///
/// Every value here matches the screens in `prototype/` 1:1 (1 dp = 1 px).
/// Nothing in a screen should hard-code a colour or a font size again.
abstract final class VitrinColors {
  // ---- brand -------------------------------------------------------------
  /// Deep green: app bar, primary buttons, prices.
  static const Color green = Color(0xFF103D2C);

  /// Pressed state of a green surface.
  static const Color greenPressed = Color(0xFF164A36);

  /// Secondary green for icons on light surfaces.
  static const Color greenMuted = Color(0xFF4E7A63);

  /// Lime: selection, discount badge, the savings accent.
  static const Color lime = Color(0xFFD5F65B);

  /// Lime washed onto white, for the savings chip background.
  static const Color limeSoft = Color(0xFFEFF8D6);

  /// Ink that stays readable on lime or limeSoft.
  static const Color limeInk = Color(0xFF0E7A45);

  // ---- surfaces ----------------------------------------------------------
  /// Page background.
  static const Color page = Color(0xFFF7F6F1);

  /// Card and sheet surface.
  static const Color surface = Color(0xFFFFFFFF);

  /// The plate a product photo sits on.
  static const Color plate = Color(0xFFF3F2EC);

  /// Hairline borders and dividers.
  static const Color line = Color(0xFFE3E1D8);

  /// Scrim behind a bottom sheet.
  static const Color scrim = Color(0x57103D2C);

  // ---- text --------------------------------------------------------------
  /// Body and titles.
  static const Color ink = Color(0xFF1B2A24);

  /// Secondary text: category, store, old price, unit price, nav labels.
  ///
  /// Nudged from `#6B7A72` (4.17:1 on the page background, below the 4.5:1
  /// text minimum) to `#4E7A63`, an existing palette value that reaches
  /// 4.53:1 there and 4.90:1 on white. See docs/design-baseline.md.
  static const Color muted = Color(0xFF4E7A63);

  /// Tertiary text: unit price, counts, hints.
  static const Color faint = Color(0xFF98A39C);

  /// Text on green.
  static const Color onGreen = Color(0xFFFFFFFF);

  // ---- semantic ----------------------------------------------------------
  /// Savings, "cheaper elsewhere", success.
  static const Color success = Color(0xFF0E7A45);

  /// Ending soon, low stock.
  static const Color warning = Color(0xFFB26A00);

  /// Errors and destructive actions.
  static const Color danger = Color(0xFFB3261E);

  /// A "cheaper at another store" strip background.
  static const Color cheaperSurface = Color(0xFFEFF4E8);

  // ---- states ------------------------------------------------------------
  /// Overlay painted on a green surface while pressed (8% white).
  static const Color pressedOnGreen = Color(0x14FFFFFF);

  /// Overlay painted on a white surface while pressed (6% green).
  static const Color pressedOnLight = Color(0x0F103D2C);

  /// Fill of a disabled control.
  static const Color disabledFill = Color(0xFFEDEBE3);

  /// Label of a disabled control.
  static const Color disabledText = Color(0xFFB3BAB4);

  /// Skeleton placeholder while a card's data loads.
  static const Color skeleton = Color(0xFFEDEBE3);

  /// Skeleton highlight sweeping across it.
  static const Color skeletonShine = Color(0xFFF6F5F0);
}

/// The type scale. Seven sizes, one per job — the live site used fifteen.
///
/// Arabic needs more line height than Latin at the same size, which is why the
/// body styles sit at 1.45 and the titles at 1.2–1.35.
abstract final class VitrinType {
  /// Bundled face; also the theme's `fontFamily`.
  static const String family = 'Tajawal';

  /// 30 / 1.15 / w700 — a hero number (basket total on a wide layout).
  static const TextStyle display = TextStyle(
    fontFamily: family,
    fontSize: 30,
    height: 1.15,
    fontWeight: FontWeight.w700,
    color: VitrinColors.ink,
  );

  /// 24 / 1.2 / w700 — page title on a detail screen.
  static const TextStyle h1 = TextStyle(
    fontFamily: family,
    fontSize: 24,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: VitrinColors.ink,
  );

  /// 20 / 1.25 / w700 — app bar title, product name.
  static const TextStyle h2 = TextStyle(
    fontFamily: family,
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: VitrinColors.ink,
  );

  /// 16 / 1.3 / w700 — a large price, a section head.
  static const TextStyle title = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: VitrinColors.ink,
  );

  /// 14 / 1.35 / w500 — card and row titles (clamped to two lines).
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: VitrinColors.ink,
  );

  /// 14 / 1.45 / w400 — running text.
  static const TextStyle body = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: VitrinColors.ink,
  );

  /// 12 / 1.4 / w400 — store, category, old price, counts.
  static const TextStyle label = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: VitrinColors.muted,
  );

  /// 11 / 1.4 / w400 — unit price, disclaimers.
  ///
  /// `muted` rather than `faint`: the unit price is the number a shopper
  /// compares pack sizes with, and `faint` reached only 2.61:1 on white where
  /// `muted` reaches 4.90:1. `faint` now carries icons only, never text.
  static const TextStyle caption = TextStyle(
    fontFamily: family,
    fontSize: 11,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: VitrinColors.muted,
  );

  /// 11 / 1.4 / w700 — a badge label.
  static const TextStyle badge = TextStyle(
    fontFamily: family,
    fontSize: 11,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: VitrinColors.green,
  );

  /// 10 / 1.2 / w500 — bottom navigation label.
  ///
  /// `muted` for the same reason as the caption: 4.90:1 on the bar.
  static const TextStyle navLabel = TextStyle(
    fontFamily: family,
    fontSize: 10,
    height: 1.2,
    fontWeight: FontWeight.w500,
    color: VitrinColors.muted,
  );
}

/// Interaction states every control must define, so no screen invents one.
///
/// | state    | fill                  | label             | rule                    |
/// |----------|-----------------------|-------------------|-------------------------|
/// | default  | token                 | token             | —                       |
/// | pressed  | token + pressedOverlay| unchanged         | no size change          |
/// | disabled | disabledFill          | disabledText      | never removed, just dim |
/// | loading  | token at 60% opacity  | replaced by spinner 16dp | tap ignored     |
/// | empty    | —                     | muted text + action | never a blank screen  |
/// | error    | —                     | danger text + retry | keeps the last data   |
abstract final class VitrinState {
  /// Opacity of a control while its action is in flight.
  static const double loadingOpacity = 0.6;

  /// Diameter of the inline spinner inside a button.
  static const double spinnerSize = 16;

  /// Opacity of a card while its image decodes.
  static const double imageLoadingOpacity = 0.4;
}

/// Layout constants. Screens read these instead of typing numbers.
abstract final class VitrinLayout {
  /// Height of the app bar, below the status bar.
  static const double appBar = 56;

  /// Height of the status bar strip the app bar paints behind.
  static const double statusBar = 24;

  /// Height of the bottom navigation bar.
  static const double bottomNav = 64;

  /// Horizontal page padding.
  static const double pagePad = 16;

  /// Gap between the two columns of the offer grid.
  static const double gridGap = 12;

  /// The square a card draws its photo in.
  static const double cardImage = 100;

  /// Height reserved for a two-line card title.
  static const double cardTitleTwoLines = 38;

  /// Smallest touch target for a primary control.
  static const double minTap = 48;

  /// Smallest touch target for an inline control (stepper, add, clear).
  static const double minTapCompact = 32;

  /// The sheet never covers more than this share of the screen.
  static const double sheetMaxHeight = 0.82;

  /// Widths the design is verified at, smallest first.
  static const List<double> verifiedWidths = [360, 390];
}
