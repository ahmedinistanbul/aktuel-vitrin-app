import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:material_ui/material_ui.dart';

/// Bounded caches for product images.
///
/// The catalog publishes images up to 3840×3840 from nineteen CDNs. Without an
/// explicit bound the on-disk cache grows until the OS reclaims it and the in-memory
/// cache holds decoded bitmaps far larger than a 72 px tile needs, which is the
/// classic way a cheap Android phone starts dropping frames.
abstract final class ProductImageCache {
  /// Maximum decoded-image bytes kept in memory (about 40 full-screen bitmaps).
  static const int maxMemoryBytes = 64 * 1024 * 1024;

  /// Maximum number of files kept on disk.
  static const int maxDiskObjects = 500;

  /// How long a cached image stays valid before it is refetched.
  static const Duration stalePeriod = Duration(days: 14);

  /// The cache manager used by every product image.
  static final CacheManager manager = CacheManager(
    Config(
      'aktuelVitrinProductImages',
      maxNrOfCacheObjects: maxDiskObjects,
      stalePeriod: stalePeriod,
    ),
  );

  /// Applies the memory bound to Flutter's image cache. Call once at startup.
  static void configureMemoryCache() {
    PaintingBinding.instance.imageCache
      ..maximumSizeBytes = maxMemoryBytes
      ..maximumSize = 300;
  }
}
