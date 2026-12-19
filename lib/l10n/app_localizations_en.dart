// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Aktuel Vitrin';

  @override
  String get searchHint => 'Search offers';

  @override
  String get retry => 'Try again';

  @override
  String get loading => 'Loading offers…';

  @override
  String get noResults => 'No offers match your search';

  @override
  String get showingCached => 'Showing saved offers';

  @override
  String get staleData => 'This data is older than 48 hours';

  @override
  String get openStore => 'Open the store';

  @override
  String get offerNotFound => 'This offer is no longer available';

  @override
  String get language => 'Language';

  @override
  String offersCount(int count) {
    return '$count offers';
  }

  @override
  String lastUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get cheaperTitle => 'Cheaper per unit';
}
