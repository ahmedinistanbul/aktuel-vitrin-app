// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/ui/shared/image_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProductImageCache', () {
    test('bounds are explicit, not defaults', () {
      expect(ProductImageCache.maxMemoryBytes, 64 * 1024 * 1024);
      expect(ProductImageCache.maxDiskObjects, 500);
      expect(ProductImageCache.stalePeriod, const Duration(days: 14));
    });

    test('applying the memory bound updates the image cache', () {
      ProductImageCache.configureMemoryCache();
      expect(
        PaintingBinding.instance.imageCache.maximumSizeBytes,
        ProductImageCache.maxMemoryBytes,
      );
    });
  });
}
