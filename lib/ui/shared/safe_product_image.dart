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
        fit: BoxFit.contain,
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
      fadeInDuration: const Duration(milliseconds: 120),
      placeholder: (context, _) => _Placeholder(size: size, label: label),
      errorWidget: (context, _, _) => _Placeholder(size: size, label: label),
    );
  }
}

final class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size, required this.label});

  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label.isEmpty ? '?' : label.characters.first.toUpperCase(),
        style: TextStyle(fontSize: size / 3, color: scheme.primary.withValues(alpha: 0.5)),
      ),
    );
  }
}
