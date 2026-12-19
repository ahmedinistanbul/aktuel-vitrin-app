// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'ایکچوئل وٹرن';

  @override
  String get searchHint => 'پیشکشوں میں تلاش کریں';

  @override
  String get retry => 'دوبارہ کوشش';

  @override
  String get loading => 'پیشکشیں لوڈ ہو رہی ہیں…';

  @override
  String get noResults => 'آپ کی تلاش سے کوئی پیشکش نہیں ملی';

  @override
  String get showingCached => 'محفوظ پیشکشیں دکھائی جا رہی ہیں';

  @override
  String get staleData => 'یہ ڈیٹا 48 گھنٹے سے پرانا ہے';

  @override
  String get openStore => 'اسٹور کھولیں';

  @override
  String get offerNotFound => 'یہ پیشکش اب دستیاب نہیں';

  @override
  String get language => 'زبان';

  @override
  String offersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پیشکشیں',
      one: 'ایک پیشکش',
      zero: 'کوئی پیشکش نہیں',
    );
    return '$_temp0';
  }

  @override
  String lastUpdated(String date) {
    return 'اپ ڈیٹ $date';
  }

  @override
  String get cheaperTitle => 'فی یونٹ سستا';

  @override
  String get fieldStore => 'اسٹور';

  @override
  String get fieldCategory => 'زمرہ';

  @override
  String get fieldUnitPrice => 'فی یونٹ قیمت';

  @override
  String get about => 'تعارف';

  @override
  String appVersion(String version) {
    return 'ایپ ورژن $version';
  }

  @override
  String get catalogUpdated => 'کیٹلاگ ڈاؤن لوڈ ہوا';

  @override
  String storesCount(int count) {
    return '$count اسٹورز';
  }

  @override
  String cacheSchema(int version) {
    return 'کیشے فارمیٹ v$version';
  }

  @override
  String get catalogSource => 'ڈیٹا ماخذ';

  @override
  String get testBuild => 'ٹیسٹ بلڈ: اسٹور ریلیز نہیں۔';

  @override
  String get filters => 'فلٹرز';

  @override
  String get sortBy => 'ترتیب';

  @override
  String get all => 'سب';

  @override
  String get clearAll => 'سب صاف کریں';

  @override
  String apply(int count) {
    return '$count پیشکشیں دکھائیں';
  }

  @override
  String get sortSmart => 'بہترین میچ';

  @override
  String get sortDiscount => 'سب سے زیادہ رعایت';

  @override
  String get sortCheapest => 'سب سے سستا';

  @override
  String get sortPriciest => 'سب سے مہنگا';

  @override
  String get stores => 'اسٹورز';

  @override
  String get categories => 'اقسام';

  @override
  String get discount => 'رعایت';

  @override
  String get price => 'قیمت';

  @override
  String discountFrom(int percent) {
    return '$percent%+';
  }

  @override
  String get share => 'شیئر';

  @override
  String get myList => 'میری فہرست';

  @override
  String get addToList => 'فہرست میں شامل کریں';

  @override
  String get emptyList => 'آپ کی فہرست خالی ہے۔ + سے شامل کریں۔';

  @override
  String get perChain => 'ہر اسٹور پر یہی فہرست';

  @override
  String missingItems(int count) {
    return '$count غائب';
  }

  @override
  String get clearList => 'فہرست خالی کریں';

  @override
  String inList(int count) {
    return 'آپ کی فہرست میں $count';
  }

  @override
  String get searchTitle => 'تلاش';

  @override
  String get recentSearches => 'حالیہ تلاشیں';

  @override
  String get clearRecent => 'صاف کریں';

  @override
  String get searchPrompt => 'مصنوعات، برانڈ یا قسم لکھیں';

  @override
  String get increaseQuantity => 'مقدار بڑھائیں';

  @override
  String get decreaseQuantity => 'مقدار کم کریں';

  @override
  String get clearSearch => 'تلاش صاف کریں';
}
