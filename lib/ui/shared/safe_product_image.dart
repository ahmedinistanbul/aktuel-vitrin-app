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

  /// First letter shown when there is no usable image.
  final String label;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx = (size * dpr).round();
    if (url.isEmpty || !ImageHosts.isAllowed(url)) {
      return _Placeholder(size: size, label: label);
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
