// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'أكتويل فيترين';

  @override
  String get searchHint => 'ابحث في العروض';

  @override
  String get retry => 'حاول تاني';

  @override
  String get loading => 'جاري تحميل العروض…';

  @override
  String get noResults => 'مفيش عروض مطابقة لبحثك';

  @override
  String get showingCached => 'بتعرض عروض محفوظة';

  @override
  String get staleData => 'البيانات دي أقدم من ٤٨ ساعة';

  @override
  String get openStore => 'افتح المتجر';

  @override
  String get offerNotFound => 'العرض ده مش متاح دلوقتي';

  @override
  String get language => 'اللغة';

  @override
  String offersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عرض',
      many: '$count عرضًا',
      few: '$count عروض',
      two: 'عرضان',
      one: 'عرض واحد',
      zero: 'لا عروض',
    );
    return '$_temp0';
  }

  @override
  String lastUpdated(String date) {
    return 'آخر تحديث $date';
  }

  @override
  String get cheaperTitle => 'أرخص للوحدة';

  @override
  String get fieldStore => 'المتجر';

  @override
  String get fieldCategory => 'القسم';

  @override
  String get fieldUnitPrice => 'سعر الوحدة';

  @override
  String get about => 'حول التطبيق';

  @override
  String appVersion(String version) {
    return 'إصدار التطبيق $version';
  }

  @override
  String get catalogUpdated => 'تاريخ تنزيل الكتالوج';

  @override
  String storesCount(int count) {
    return '$count سلسلة';
  }

  @override
  String cacheSchema(int version) {
    return 'صيغة التخزين v$version';
  }

  @override
  String get catalogSource => 'مصدر البيانات';

  @override
  String get testBuild => 'نسخة تجريبية: ليست للنشر على المتجر.';

  @override
  String get filters => 'الفلاتر';

  @override
  String get sortBy => 'الترتيب';

  @override
  String get all => 'الكل';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String apply(int count) {
    return 'اعرض $count عرضاً';
  }

  @override
  String get sortSmart => 'الأنسب أولاً';

  @override
  String get sortDiscount => 'أعلى خصم';

  @override
  String get sortCheapest => 'الأرخص أولاً';

  @override
  String get sortPriciest => 'الأغلى أولاً';

  @override
  String get stores => 'المتاجر';

  @override
  String get categories => 'الأقسام';

  @override
  String get discount => 'الخصم';

  @override
  String get price => 'السعر';

  @override
  String discountFrom(int percent) {
    return '$percent%+';
  }

  @override
  String get share => 'مشاركة';

  @override
  String get myList => 'قائمتي';

  @override
  String get addToList => 'أضف إلى قائمتي';

  @override
  String get emptyList => 'قائمتك فارغة. أضف عرضاً بزر +';

  @override
  String get perChain => 'نفس القائمة في كل سلسلة';

  @override
  String missingItems(int count) {
    return 'ناقص $count';
  }

  @override
  String get clearList => 'تفريغ القائمة';

  @override
  String inList(int count) {
    return '$count في قائمتك';
  }

  @override
  String get searchTitle => 'البحث';

  @override
  String get recentSearches => 'آخر ما بحثت عنه';

  @override
  String get clearRecent => 'مسح';

  @override
  String get searchPrompt => 'اكتب منتج أو ماركة أو قسم';

  @override
  String get increaseQuantity => 'زود الكمية';

  @override
  String get decreaseQuantity => 'قلل الكمية';

  @override
  String get clearSearch => 'امسح البحث';
}
