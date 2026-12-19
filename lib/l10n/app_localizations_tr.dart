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
    return '$count teklif';
  }

  @override
  String lastUpdated(String date) {
    return 'Güncelleme $date';
  }

  @override
  String get cheaperTitle => 'Birim fiyatı daha düşük';
}
