import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/data/sources/offers_local_source.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_state.dart';
import 'package:aktuel_vitrin_app/ui/shared/bidi.dart';
import 'package:aktuel_vitrin_app/ui/shared/date_format.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What the app is, where its data comes from, and how old that data is.
///
/// The screen is deliberately read-only: it answers "which build am I running
/// and which catalog am I looking at" without any network call of its own.
final class AboutScreen extends ConsumerWidget {
  /// Creates the screen.
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(offersControllerProvider);
    final config = ref.watch(configProvider);
    final theme = Theme.of(context);

    final ready = state is OffersReady ? state : null;
    final stores = ready == null ? 0 : ready.offers.map((offer) => offer.store).toSet().length;
    final downloaded = ready == null
        ? null
        // The month name follows the interface language; the digits stay Latin
        // like the prices. See formatDateTime.
        : formatDateTime(ready.fetchedAt.toLocal(), Localizations.localeOf(context));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.about)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset('assets/branding/app_icon.png', width: 56, height: 56),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.appTitle, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      // Isolated: without it an RTL paragraph reorders `0.1.0+1`
                      // into `1+0.1.0`.
                      l10n.appVersion(Bidi.isolate(AppInfo.version)),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.event_available),
                  title: Text(l10n.catalogUpdated),
                  subtitle: Text(downloaded ?? l10n.loading),
                ),
                ListTile(
                  leading: const Icon(Icons.storefront),
                  title: Text(l10n.storesCount(stores)),
                  subtitle: ready == null ? null : Text(l10n.offersCount(ready.offers.length)),
                ),
                ListTile(
                  leading: const Icon(Icons.storage),
                  title: Text(l10n.cacheSchema(OffersLocalSource.schemaVersion)),
                ),
                ListTile(
                  leading: const Icon(Icons.public),
                  title: Text(l10n.catalogSource),
                  subtitle: Text(config.offersUrl),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.testBuild,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    );
  }
}

/// Build identity shown on the About screen.
abstract final class AppInfo {
  /// Human-readable version, kept in step with `pubspec.yaml`.
  static const String version = '0.1.0+1';
}
