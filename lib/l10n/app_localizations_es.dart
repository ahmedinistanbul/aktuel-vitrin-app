// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Aktuel Vitrin';

  @override
  String get searchHint => 'Buscar ofertas';

  @override
  String get retry => 'Reintentar';

  @override
  String get loading => 'Cargando ofertas…';

  @override
  String get noResults => 'Ninguna oferta coincide';

  @override
  String get showingCached => 'Mostrando ofertas guardadas';

  @override
  String get staleData => 'Estos datos tienen más de 48 horas';

  @override
  String get openStore => 'Abrir la tienda';

  @override
  String get offerNotFound => 'Esta oferta ya no está disponible';

  @override
  String get language => 'Idioma';

  @override
  String offersCount(int count) {
    return '$count ofertas';
  }

  @override
  String lastUpdated(String date) {
    return 'Actualizado $date';
  }

  @override
  String get cheaperTitle => 'Más barato por unidad';
}
