import 'package:material_ui/material_ui.dart';

/// The design tokens every screen builds from.
///
/// Nothing in the UI types a raw number for spacing, radius or shadow: the scale
/// below is the single source, so a change lands everywhere at once and the
/// screens stay visually consistent in both directions.
abstract final class Insets {
  /// 4 logical pixels.
  static const double xs = 4;

  /// 8 logical pixels.
  static const double sm = 8;

  /// 12 logical pixels.
  static const double md = 12;

  /// 16 logical pixels.
  static const double lg = 16;

  /// 24 logical pixels.
  static const double xl = 24;

  /// 32 logical pixels.
  static const double xxl = 32;

  /// Standard page padding.
  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: lg);

  /// Padding inside a card.
  static const EdgeInsets card = EdgeInsets.all(md);
}

/// Corner radii.
abstract final class Radii {
  /// 8 logical pixels, for chips and small controls.
  static const double sm = 8;

  /// 12 logical pixels, for inputs.
  static const double md = 12;

  /// 16 logical pixels, the card radius.
  static const double lg = 16;

  /// 24 logical pixels, for sheets and pills.
  static const double xl = 24;

  /// 8 logical pixels, for badges and small plates.
  static const BorderRadius sm8 = BorderRadius.all(Radius.circular(sm));

  /// 10 logical pixels, for the add button on a card.
  static const BorderRadius sm10 = BorderRadius.all(Radius.circular(10));

  /// Card radius as a border radius.
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));

  /// Pill radius.
  static const BorderRadius pill = BorderRadius.all(Radius.circular(xl));
}

/// The light, low shadows the cards use.
abstract final class Shadows {
  /// A card resting on the page background.
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0F103D2C), blurRadius: 12, offset: Offset(0, 4)),
  ];

  /// A card lifted by a tap or drag.
  static const List<BoxShadow> lifted = [
    BoxShadow(color: Color(0x1A103D2C), blurRadius: 20, offset: Offset(0, 8)),
  ];
}

/// Shared motion durations.
abstract final class Motion {
  /// Small state changes, such as a chip selection.
  static const Duration quick = Duration(milliseconds: 150);

  /// Card entrance and sheet transitions.
  static const Duration normal = Duration(milliseconds: 260);

  /// Stagger between cards entering the list.
  static const Duration stagger = Duration(milliseconds: 40);

  /// Whether the platform asks for reduced motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [base], or no time at all when the platform asks for reduced motion.
  ///
  /// Reduce Motion removes the animation, not the change: a photo still
  /// appears, a sheet still opens, a page still pushes. See
  /// `VitrinPageTransitionsBuilder` for routes.
  static Duration of(BuildContext context, Duration base) =>
      reduced(context) ? Duration.zero : base;
}
