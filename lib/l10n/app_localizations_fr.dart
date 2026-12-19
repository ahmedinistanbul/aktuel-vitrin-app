// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Aktuel Vitrin';

  @override
  String get searchHint => 'Rechercher des offres';

  @override
  String get retry => 'Réessayer';

  @override
  String get loading => 'Chargement des offres…';

  @override
  String get noResults => 'Aucune offre ne correspond';

  @override
  String get showingCached => 'Offres enregistrées affichées';

  @override
  String get staleData => 'Ces données ont plus de 48 heures';

  @override
  String get openStore => 'Ouvrir le magasin';

  @override
  String get offerNotFound => 'Cette offre n\'est plus disponible';

  @override
  String get language => 'Langue';

  @override
  String offersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offres',
      one: '1 offre',
      zero: 'Aucune offre',
    );
    return '$_temp0';
  }

  @override
  String lastUpdated(String date) {
    return 'Mis à jour $date';
  }

  @override
  String get cheaperTitle => 'Moins cher à l’unité';

  @override
  String get fieldStore => 'Magasin';

  @override
  String get fieldCategory => 'Catégorie';

  @override
  String get fieldUnitPrice => 'Prix à l’unité';
}
