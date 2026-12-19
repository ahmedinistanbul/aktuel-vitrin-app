// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'آکتول ویترین';

  @override
  String get searchHint => 'جستجوی پیشنهادها';

  @override
  String get retry => 'تلاش دوباره';

  @override
  String get loading => 'در حال بارگذاری…';

  @override
  String get noResults => 'پیشنهادی مطابق جستجو نیست';

  @override
  String get showingCached => 'پیشنهادهای ذخیره‌شده';

  @override
  String get staleData => 'این داده بیش از ۴۸ ساعت قدیمی است';

  @override
  String get openStore => 'باز کردن فروشگاه';

  @override
  String get offerNotFound => 'این پیشنهاد دیگر موجود نیست';

  @override
  String get language => 'زبان';

  @override
  String offersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پیشنهاد',
      one: 'یک پیشنهاد',
      zero: 'بدون پیشنهاد',
    );
    return '$_temp0';
  }

  @override
  String lastUpdated(String date) {
    return 'به‌روزرسانی $date';
  }

  @override
  String get cheaperTitle => 'ارزان‌تر به ازای واحد';

  @override
  String get fieldStore => 'فروشگاه';

  @override
  String get fieldCategory => 'دسته';

  @override
  String get fieldUnitPrice => 'قیمت واحد';

  @override
  String get about => 'درباره';

  @override
  String appVersion(String version) {
    return 'نسخه برنامه $version';
  }

  @override
  String get catalogUpdated => 'کاتالوگ دانلود شد';

  @override
  String storesCount(int count) {
    return '$count فروشگاه';
  }

  @override
  String cacheSchema(int version) {
    return 'قالب حافظه v$version';
  }

  @override
  String get catalogSource => 'منبع داده';

  @override
  String get testBuild => 'نسخه آزمایشی: نسخه فروشگاه نیست.';

  @override
  String get filters => 'فیلترها';

  @override
  String get sortBy => 'ترتیب';

  @override
  String get all => 'همه';

  @override
  String get clearAll => 'پاک کردن همه';

  @override
  String apply(int count) {
    return 'نمایش $count پیشنهاد';
  }

  @override
  String get sortSmart => 'مناسب‌ترین';

  @override
  String get sortDiscount => 'بیشترین تخفیف';

  @override
  String get sortCheapest => 'ارزان‌ترین';

  @override
  String get sortPriciest => 'گران‌ترین';

  @override
  String get stores => 'فروشگاه‌ها';

  @override
  String get categories => 'دسته‌ها';

  @override
  String get discount => 'تخفیف';

  @override
  String get price => 'قیمت';

  @override
  String discountFrom(int percent) {
    return '$percent%+';
  }

  @override
  String get share => 'اشتراک';

  @override
  String get myList => 'لیست من';

  @override
  String get addToList => 'افزودن به لیست';

  @override
  String get emptyList => 'لیست شما خالی است. با + اضافه کنید.';

  @override
  String get perChain => 'همان لیست در هر فروشگاه';

  @override
  String missingItems(int count) {
    return '$count ناموجود';
  }

  @override
  String get clearList => 'پاک کردن لیست';

  @override
  String inList(int count) {
    return '$count در لیست شما';
  }

  @override
  String get searchTitle => 'جستجو';

  @override
  String get recentSearches => 'جستجوهای اخیر';

  @override
  String get clearRecent => 'پاک کردن';

  @override
  String get searchPrompt => 'نام کالا، برند یا دسته';

  @override
  String get increaseQuantity => 'افزایش تعداد';

  @override
  String get decreaseQuantity => 'کاهش تعداد';

  @override
  String get clearSearch => 'پاک کردن جستجو';
}
