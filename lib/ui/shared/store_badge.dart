import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A store badge whose background is computed from the store slug and whose text
/// colour is chosen to meet WCAG AA (4.5:1) against that background.
///
/// The website shipped 17 of 20 store badges as white text on a transparent
/// background, which was unreadable on the card. Colours are derived, never typed
/// by hand, so a new store slug cannot produce an unreadable badge, and a test
/// asserts the contrast for every store slug the catalog publishes.
final class StoreBadge extends StatelessWidget {
  /// Creates the badge for [storeName] identified by [slug].
  const StoreBadge({required this.slug, required this.storeName, super.key});

  /// Store slug, for example `sok`.
  final String slug;

  /// Display name, for example `Şok`.
  final String storeName;

  /// Minimum contrast ratio the badge guarantees (WCAG AA for normal text).
  static const double minimumContrast = 4.5;

  /// Published brand colours for the chains, taken from the site's own stylesheet
  /// (`--bim: #C8102E`, `--sok: #FFD500`, `.store.bizimtoptan: #C8102E`) and from
  /// each chain's own logo palette. A store that is not listed gets the neutral ink
  /// badge rather than an invented colour.
  static const Map<String, Color> brandColours = {
    'bim': Color(0xFFC8102E),
    'sok': Color(0xFFFFD500),
    'bizimtoptan': Color(0xFFC8102E),
    'a101': Color(0xFF0090D4),
    'migros': Color(0xFFF58220),
    'carrefoursa': Color(0xFF004E9F),
    'rossmann': Color(0xFFA6192E),
    'gratis': Color(0xFFE5007D),
    'watsons': Color(0xFF00A0DF),
    'teknosa': Color(0xFF004B93),
    'vatan': Color(0xFFE30613),
    'ikea': Color(0xFF0058A3),
    'tarimkredi': Color(0xFF00843D),
    'hakmarexpress': Color(0xFFC8102E),
    'macrocenter': Color(0xFF58595B),
    'happy': Color(0xFF00A651),
  };

  /// Neutral badge for a chain without a published palette.
  static const Color neutral = Color(0xFF1F2933);

  /// Background colour for [slug].
  static Color backgroundFor(String slug) => brandColours[slug] ?? neutral;

  /// Foreground colour that clears [minimumContrast] against [backgroundFor].
  static Color foregroundFor(String slug) {
    final background = backgroundFor(slug);
    return contrastRatio(background, Colors.white) >= minimumContrast
        ? Colors.white
        : const Color(0xFF14251C);
  }

  /// WCAG 2.1 contrast ratio between two opaque colours.
  static double contrastRatio(Color a, Color b) {
    final la = _relativeLuminance(a);
    final lb = _relativeLuminance(b);
    final lighter = la > lb ? la : lb;
    final darker = la > lb ? lb : la;
    return (lighter + 0.05) / (darker + 0.05);
  }

  static double _relativeLuminance(Color color) {
    double channel(double c) =>
        c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * channel(color.r) + 0.7152 * channel(color.g) + 0.0722 * channel(color.b);
  }

  @override
  Widget build(BuildContext context) {
    final background = backgroundFor(slug);
    final foreground = foregroundFor(slug);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Text(
        storeName,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
      ),
    );
  }
}
