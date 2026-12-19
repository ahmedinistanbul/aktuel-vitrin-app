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
    return '$count عرض';
  }

  @override
  String lastUpdated(String date) {
    return 'آخر تحديث $date';
  }

  @override
  String get cheaperTitle => 'أرخص للوحدة';
}
