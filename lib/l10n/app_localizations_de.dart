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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Angebote',
      one: '1 Angebot',
      zero: 'Keine Angebote',
    );
    return '$_temp0';
  }

  @override
  String lastUpdated(String date) {
    return 'Aktualisiert $date';
  }

  @override
  String get cheaperTitle => 'Günstiger pro Einheit';

  @override
  String get fieldStore => 'Markt';

  @override
  String get fieldCategory => 'Kategorie';

  @override
  String get fieldUnitPrice => 'Preis pro Einheit';

  @override
  String get about => 'Über';

  @override
  String appVersion(String version) {
    return 'App-Version $version';
  }

  @override
  String get catalogUpdated => 'Katalog heruntergeladen';

  @override
  String storesCount(int count) {
    return '$count Märkte';
  }

  @override
  String cacheSchema(int version) {
    return 'Cache-Format v$version';
  }

  @override
  String get catalogSource => 'Datenquelle';

  @override
  String get testBuild => 'Testversion: keine Store-Version.';

  @override
  String get filters => 'Filter';

  @override
  String get sortBy => 'Sortieren';

  @override
  String get all => 'Alle';

  @override
  String get clearAll => 'Zurücksetzen';

  @override
  String apply(int count) {
    return '$count Angebote zeigen';
  }

  @override
  String get sortSmart => 'Beste Übereinstimmung';

  @override
  String get sortDiscount => 'Größter Rabatt';

  @override
  String get sortCheapest => 'Günstigste zuerst';

  @override
  String get sortPriciest => 'Teuerste zuerst';

  @override
  String get stores => 'Märkte';

  @override
  String get categories => 'Kategorien';

  @override
  String get discount => 'Rabatt';

  @override
  String get price => 'Preis';

  @override
  String discountFrom(int percent) {
    return '$percent%+';
  }

  @override
  String get share => 'Teilen';

  @override
  String get myList => 'Meine Liste';

  @override
  String get addToList => 'Zur Liste';

  @override
  String get emptyList => 'Deine Liste ist leer. Füge mit + ein Angebot hinzu.';

  @override
  String get perChain => 'Dieselbe Liste je Kette';

  @override
  String missingItems(int count) {
    return '$count fehlt';
  }

  @override
  String get clearList => 'Liste leeren';

  @override
  String inList(int count) {
    return '$count in deiner Liste';
  }

  @override
  String get searchTitle => 'Suche';

  @override
  String get recentSearches => 'Letzte Suchen';

  @override
  String get clearRecent => 'Löschen';

  @override
  String get searchPrompt => 'Produkt, Marke oder Kategorie';

  @override
  String get increaseQuantity => 'Menge erhöhen';

  @override
  String get decreaseQuantity => 'Menge verringern';

  @override
  String get clearSearch => 'Suche löschen';
}
