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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offers',
      one: '1 offer',
      zero: 'No offers',
    );
    return '$_temp0';
  }

  @override
  String lastUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get cheaperTitle => 'Cheaper per unit';

  @override
  String get fieldStore => 'Store';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldUnitPrice => 'Unit price';

  @override
  String get about => 'About';

  @override
  String appVersion(String version) {
    return 'App version $version';
  }

  @override
  String get catalogUpdated => 'Catalog downloaded';

  @override
  String storesCount(int count) {
    return '$count stores';
  }

  @override
  String cacheSchema(int version) {
    return 'Cache format v$version';
  }

  @override
  String get catalogSource => 'Data source';

  @override
  String get testBuild => 'Test build: not a store release.';

  @override
  String get filters => 'Filters';

  @override
  String get sortBy => 'Sort by';

  @override
  String get all => 'All';

  @override
  String get clearAll => 'Clear all';

  @override
  String apply(int count) {
    return 'Show $count offers';
  }

  @override
  String get sortSmart => 'Best match';

  @override
  String get sortDiscount => 'Biggest discount';

  @override
  String get sortCheapest => 'Cheapest first';

  @override
  String get sortPriciest => 'Most expensive first';

  @override
  String get stores => 'Stores';

  @override
  String get categories => 'Categories';

  @override
  String get discount => 'Discount';

  @override
  String get price => 'Price';

  @override
  String discountFrom(int percent) {
    return '$percent%+';
  }

  @override
  String get share => 'Share';

  @override
  String get myList => 'My list';

  @override
  String get addToList => 'Add to my list';

  @override
  String get emptyList => 'Your list is empty. Add an offer with the + button.';

  @override
  String get perChain => 'The same list at each chain';

  @override
  String missingItems(int count) {
    return 'missing $count';
  }

  @override
  String get clearList => 'Clear the list';

  @override
  String inList(int count) {
    return '$count in your list';
  }

  @override
  String get searchTitle => 'Search';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clearRecent => 'Clear';

  @override
  String get searchPrompt => 'Type a product, brand or category';

  @override
  String get increaseQuantity => 'Increase quantity';

  @override
  String get decreaseQuantity => 'Decrease quantity';

  @override
  String get clearSearch => 'Clear search';
}
