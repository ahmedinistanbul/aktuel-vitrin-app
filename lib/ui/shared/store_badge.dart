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

  /// Background colour for [slug]: a stable hue at a lightness that keeps white
  /// text readable (see [contrastRatio]).
  static Color backgroundFor(String slug) {
    final hue = (_hash(slug) % 360).toDouble();
    // Start dark and walk down until white text clears AA. Deterministic.
    var lightness = 0.42;
    while (lightness > 0.05) {
      final candidate = HSLColor.fromAHSL(1, hue, 0.55, lightness).toColor();
      if (contrastRatio(candidate, Colors.white) >= minimumContrast) return candidate;
      lightness -= 0.02;
    }
    return const Color(0xFF1B1B1B);
  }

  /// Foreground colour that pairs with [backgroundFor] for [slug].
  static Color foregroundFor(String slug) =>
      contrastRatio(backgroundFor(slug), Colors.white) >= minimumContrast
      ? Colors.white
      : Colors.black;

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

  static int _hash(String value) {
    var hash = 0x811C9DC5;
    for (final unit in value.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7FFFFFFF;
    }
    return hash;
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
