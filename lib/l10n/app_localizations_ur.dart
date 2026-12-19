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
}
