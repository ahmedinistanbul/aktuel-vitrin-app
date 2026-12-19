// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Aktuel Vitrin';

  @override
  String get searchHint => 'Angebote durchsuchen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get loading => 'Angebote werden geladen…';

  @override
  String get noResults => 'Keine Angebote gefunden';

  @override
  String get showingCached => 'Gespeicherte Angebote werden gezeigt';

  @override
  String get staleData => 'Diese Daten sind älter als 48 Stunden';

  @override
  String get openStore => 'Markt öffnen';

  @override
  String get offerNotFound => 'Dieses Angebot gibt es nicht mehr';

  @override
  String get language => 'Sprache';

  @override
  String offersCount(int count) {
    return '$count Angebote';
  }

  @override
  String lastUpdated(String date) {
    return 'Aktualisiert $date';
  }

  @override
  String get cheaperTitle => 'Günstiger pro Einheit';
}
