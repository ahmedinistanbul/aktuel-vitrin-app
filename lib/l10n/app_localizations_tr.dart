// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Aktuel Vitrin';

  @override
  String get searchHint => 'Tekliflerde ara';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get loading => 'Teklifler yükleniyor…';

  @override
  String get noResults => 'Aramanla eşleşen teklif yok';

  @override
  String get showingCached => 'Kayıtlı teklifler gösteriliyor';

  @override
  String get staleData => 'Bu veri 48 saatten eski';

  @override
  String get openStore => 'Mağazayı aç';

  @override
  String get offerNotFound => 'Bu teklif artık yok';

  @override
  String get language => 'Dil';

  @override
  String offersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teklif',
      one: '1 teklif',
      zero: 'Teklif yok',
    );
    return '$_temp0';
  }

  @override
  String lastUpdated(String date) {
    return 'Güncelleme $date';
  }

  @override
  String get cheaperTitle => 'Birim fiyatı daha düşük';

  @override
  String get fieldStore => 'Mağaza';

  @override
  String get fieldCategory => 'Kategori';

  @override
  String get fieldUnitPrice => 'Birim fiyatı';

  @override
  String get about => 'Hakkında';

  @override
  String appVersion(String version) {
    return 'Uygulama sürümü $version';
  }

  @override
  String get catalogUpdated => 'Katalog indirildi';

  @override
  String storesCount(int count) {
    return '$count market';
  }

  @override
  String cacheSchema(int version) {
    return 'Önbellek biçimi v$version';
  }

  @override
  String get catalogSource => 'Veri kaynağı';

  @override
  String get testBuild => 'Test sürümü: mağaza sürümü değildir.';

  @override
  String get filters => 'Filtreler';

  @override
  String get sortBy => 'Sırala';

  @override
  String get all => 'Tümü';

  @override
  String get clearAll => 'Temizle';

  @override
  String apply(int count) {
    return '$count teklifi göster';
  }

  @override
  String get sortSmart => 'En uygun';

  @override
  String get sortDiscount => 'En yüksek indirim';

  @override
  String get sortCheapest => 'En ucuz';

  @override
  String get sortPriciest => 'En pahalı';

  @override
  String get stores => 'Marketler';

  @override
  String get categories => 'Kategoriler';

  @override
  String get discount => 'İndirim';

  @override
  String get price => 'Fiyat';

  @override
  String discountFrom(int percent) {
    return '%$percent+';
  }

  @override
  String get share => 'Paylaş';

  @override
  String get myList => 'Listem';

  @override
  String get addToList => 'Listeme ekle';

  @override
  String get emptyList => 'Listen boş. + ile teklif ekle.';

  @override
  String get perChain => 'Aynı liste her markette';

  @override
  String missingItems(int count) {
    return '$count eksik';
  }

  @override
  String get clearList => 'Listeyi temizle';

  @override
  String inList(int count) {
    return 'Listenizde $count';
  }

  @override
  String get searchTitle => 'Ara';

  @override
  String get recentSearches => 'Son aramalar';

  @override
  String get clearRecent => 'Temizle';

  @override
  String get searchPrompt => 'Ürün, marka veya kategori yaz';

  @override
  String get increaseQuantity => 'Adedi artır';

  @override
  String get decreaseQuantity => 'Adedi azalt';

  @override
  String get clearSearch => 'Aramayı temizle';
}
