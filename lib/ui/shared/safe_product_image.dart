import 'package:aktuel_vitrin_app/design/vitrin_tokens.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:aktuel_vitrin_app/ui/shared/image_cache.dart';
import 'package:aktuel_vitrin_app/ui/shared/image_hosts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// A product image that only loads from allowlisted store CDNs.
final class SafeProductImage extends StatelessWidget {
  /// Creates the image widget.
  const SafeProductImage({required this.url, required this.size, this.label = '', super.key});

  /// The image URL published in the catalog.
  final String url;

  /// Rendered square size in logical pixels.
  final double size;

  /// Lets the screenshot tests draw a real product photo instead of the network
  /// image, which a widget test cannot download. Never set in a shipped build.
  @visibleForTesting
  static ImageProvider Function(String url)? debugImageOverride;

  /// Whether the test override is active, so network-only paths stay out of tests.
  static bool get debugImagesEnabled => debugImageOverride != null;

  /// First letter shown when there is no usable image.
  final String label;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx = (size * dpr).round();
    if (url.isEmpty || !ImageHosts.isAllowed(url)) {
      return _Placeholder(size: size, label: label);
    }
    final override = debugImageOverride;
    if (override != null) {
      return Image(
        image: override(url),
        width: size,
        height: size,
        errorBuilder: (context, _, _) => _Placeholder(size: size, label: label),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      cacheManager: ProductImageCache.manager,
      width: size,
      height: size,
      fit: BoxFit.contain,
      memCacheWidth: cachePx,
      memCacheHeight: cachePx,
      // Reduce Motion: the photo still appears, it just does not fade in.
      fadeInDuration: Motion.of(context, const Duration(milliseconds: 120)),
      placeholder: (context, _) => _Placeholder(size: size, label: label),
      errorWidget: (context, _, _) => _Placeholder(size: size, label: label),
    );
  }
}

/// A neutral stand-in for an offer without a picture.
///
/// No text at all: a label here would need a translation in nine languages and
/// would still be unreadable inside a 60dp plate. A muted picture glyph on the
/// plate says the same thing in every language.
final class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size, required this.label});

  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label.isEmpty ? null : label,
      image: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: VitrinColors.plate, borderRadius: Radii.sm8),
        child: Icon(Icons.image_outlined, size: size * 0.45, color: VitrinColors.faint),
      ),
    );
  }
}
