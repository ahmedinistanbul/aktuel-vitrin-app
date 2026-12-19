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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ofertas',
      one: '1 oferta',
      zero: 'Sin ofertas',
    );
    return '$_temp0';
  }

  @override
  String lastUpdated(String date) {
    return 'Actualizado $date';
  }

  @override
  String get cheaperTitle => 'Más barato por unidad';

  @override
  String get fieldStore => 'Tienda';

  @override
  String get fieldCategory => 'Categoría';

  @override
  String get fieldUnitPrice => 'Precio por unidad';

  @override
  String get about => 'Acerca de';

  @override
  String appVersion(String version) {
    return 'Versión de la app $version';
  }

  @override
  String get catalogUpdated => 'Catálogo descargado';

  @override
  String storesCount(int count) {
    return '$count cadenas';
  }

  @override
  String cacheSchema(int version) {
    return 'Formato de caché v$version';
  }

  @override
  String get catalogSource => 'Fuente de datos';

  @override
  String get testBuild => 'Versión de prueba: no es una versión de tienda.';

  @override
  String get filters => 'Filtros';

  @override
  String get sortBy => 'Ordenar';

  @override
  String get all => 'Todo';

  @override
  String get clearAll => 'Borrar todo';

  @override
  String apply(int count) {
    return 'Ver $count ofertas';
  }

  @override
  String get sortSmart => 'Mejor coincidencia';

  @override
  String get sortDiscount => 'Mayor descuento';

  @override
  String get sortCheapest => 'Más barato';

  @override
  String get sortPriciest => 'Más caro';

  @override
  String get stores => 'Tiendas';

  @override
  String get categories => 'Categorías';

  @override
  String get discount => 'Descuento';

  @override
  String get price => 'Precio';

  @override
  String discountFrom(int percent) {
    return '$percent%+';
  }

  @override
  String get share => 'Compartir';

  @override
  String get myList => 'Mi lista';

  @override
  String get addToList => 'Añadir a mi lista';

  @override
  String get emptyList => 'Tu lista está vacía. Añade una oferta con +.';

  @override
  String get perChain => 'La misma lista en cada cadena';

  @override
  String missingItems(int count) {
    return 'faltan $count';
  }

  @override
  String get clearList => 'Vaciar la lista';

  @override
  String inList(int count) {
    return '$count en tu lista';
  }

  @override
  String get searchTitle => 'Buscar';

  @override
  String get recentSearches => 'Búsquedas recientes';

  @override
  String get clearRecent => 'Borrar';

  @override
  String get searchPrompt => 'Escribe producto, marca o categoría';

  @override
  String get increaseQuantity => 'Aumentar cantidad';

  @override
  String get decreaseQuantity => 'Reducir cantidad';

  @override
  String get clearSearch => 'Borrar búsqueda';
}
