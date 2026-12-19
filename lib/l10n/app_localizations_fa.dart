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
    return '$count پیشنهاد';
  }

  @override
  String lastUpdated(String date) {
    return 'به‌روزرسانی $date';
  }

  @override
  String get cheaperTitle => 'ارزان‌تر به ازای واحد';
}
