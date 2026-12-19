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

  @override
  String get about => 'À propos';

  @override
  String appVersion(String version) {
    return 'Version de l\'app $version';
  }

  @override
  String get catalogUpdated => 'Catalogue téléchargé';

  @override
  String storesCount(int count) {
    return '$count enseignes';
  }

  @override
  String cacheSchema(int version) {
    return 'Format du cache v$version';
  }

  @override
  String get catalogSource => 'Source des données';

  @override
  String get testBuild => 'Version de test : pas une version store.';

  @override
  String get filters => 'Filtres';

  @override
  String get sortBy => 'Trier';

  @override
  String get all => 'Tout';

  @override
  String get clearAll => 'Tout effacer';

  @override
  String apply(int count) {
    return 'Voir $count offres';
  }

  @override
  String get sortSmart => 'Plus pertinent';

  @override
  String get sortDiscount => 'Plus grosse remise';

  @override
  String get sortCheapest => 'Moins cher';

  @override
  String get sortPriciest => 'Plus cher';

  @override
  String get stores => 'Enseignes';

  @override
  String get categories => 'Catégories';

  @override
  String get discount => 'Remise';

  @override
  String get price => 'Prix';

  @override
  String discountFrom(int percent) {
    return '$percent%+';
  }

  @override
  String get share => 'Partager';

  @override
  String get myList => 'Ma liste';

  @override
  String get addToList => 'Ajouter à ma liste';

  @override
  String get emptyList => 'Votre liste est vide. Ajoutez une offre avec +.';

  @override
  String get perChain => 'La même liste par enseigne';

  @override
  String missingItems(int count) {
    return '$count manquant';
  }

  @override
  String get clearList => 'Vider la liste';

  @override
  String inList(int count) {
    return '$count dans votre liste';
  }

  @override
  String get searchTitle => 'Rechercher';

  @override
  String get recentSearches => 'Recherches récentes';

  @override
  String get clearRecent => 'Effacer';

  @override
  String get searchPrompt => 'Produit, marque ou catégorie';

  @override
  String get increaseQuantity => 'Augmenter la quantité';

  @override
  String get decreaseQuantity => 'Diminuer la quantité';

  @override
  String get clearSearch => 'Effacer la recherche';
}
