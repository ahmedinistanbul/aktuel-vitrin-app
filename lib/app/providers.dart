import 'dart:async';

import 'package:aktuel_vitrin_app/core/clock.dart';
import 'package:aktuel_vitrin_app/core/config.dart';
import 'package:aktuel_vitrin_app/data/repositories/offers_repository_impl.dart';
import 'package:aktuel_vitrin_app/data/sources/locale_store.dart';
import 'package:aktuel_vitrin_app/data/sources/offers_local_source.dart';
import 'package:aktuel_vitrin_app/data/sources/offers_remote_source.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

/// Compile-time configuration.
final configProvider = Provider<AppConfig>((ref) => const AppConfig());

/// Time source, overridable in tests.
final clockProvider = Provider<Clock>((ref) => systemNow);

/// Shared HTTP client; closed when the container is disposed.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Remote catalog source.
final remoteSourceProvider = Provider<OffersRemoteSource>((ref) {
  return OffersRemoteSource(ref.watch(httpClientProvider), config: ref.watch(configProvider));
});

/// On-disk catalog cache.
final localSourceProvider = Provider<OffersLocalSource>((ref) => OffersLocalSource());

/// The catalog repository used by the UI.
final offersRepositoryProvider = Provider<OffersRepository>((ref) {
  return OffersRepositoryImpl(
    ref.watch(remoteSourceProvider),
    ref.watch(localSourceProvider),
    ref.watch(clockProvider),
  );
});

/// The language the user picked, or `null` to follow the device.
final class LocaleNotifier extends Notifier<Locale?> {
  // The site opens in Arabic, so the app does too. A stored choice, if there is
  // one, replaces it as soon as it is read.
  // The stored choice is read in main() and handed over here, so this never
  // has to write state after an await.
  @override
  Locale? build() => ref.watch(initialLocaleProvider) ?? const Locale('ar');

  /// The selected language; Arabic unless the user picked another.
  Locale? get locale => state;

  /// Switches the interface language and keeps the choice on the device.
  set locale(Locale value) {
    state = value;
    unawaited(ref.read(localeStoreProvider).write(value.toLanguageTag()));
  }
}

/// Holds the user's language choice.
final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(LocaleNotifier.new);

/// Where the language choice is kept between launches.
final localeStoreProvider = Provider<LocaleStore>((ref) => LocaleStore());

/// The language read from disk before the first frame; overridden in main().
final initialLocaleProvider = Provider<Locale?>((ref) => null);
