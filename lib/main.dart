import 'package:aktuel_vitrin_app/app/app.dart';
import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/data/sources/locale_store.dart';
import 'package:aktuel_vitrin_app/ui/shared/image_cache.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Entry point: one provider scope for the whole app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ProductImageCache.configureMemoryCache();
  // The stored language is read before the first frame, so a Turkish user never
  // sees an Arabic screen flash before it switches.
  final stored = await LocaleStore().read();
  runApp(
    ProviderScope(
      overrides: [initialLocaleProvider.overrideWithValue(_parseLocale(stored))],
      child: const AktuelVitrinApp(),
    ),
  );
}

/// Turns a stored language tag into a [Locale], or null when there is none.
Locale? _parseLocale(String? tag) {
  if (tag == null || tag.isEmpty) return null;
  final parts = tag.split(RegExp('[-_]'));
  return Locale(parts.first, parts.length > 1 ? parts[1] : null);
}
