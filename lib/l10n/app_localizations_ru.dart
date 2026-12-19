// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Aktuel Vitrin';

  @override
  String get searchHint => 'Поиск предложений';

  @override
  String get retry => 'Повторить';

  @override
  String get loading => 'Загрузка предложений…';

  @override
  String get noResults => 'Ничего не найдено';

  @override
  String get showingCached => 'Показаны сохранённые предложения';

  @override
  String get staleData => 'Эти данные старше 48 часов';

  @override
  String get openStore => 'Открыть магазин';

  @override
  String get offerNotFound => 'Это предложение больше недоступно';

  @override
  String get language => 'Язык';

  @override
  String offersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count предложения',
      many: '$count предложений',
      few: '$count предложения',
      one: '1 предложение',
      zero: 'Нет предложений',
    );
    return '$_temp0';
  }

  @override
  String lastUpdated(String date) {
    return 'Обновлено $date';
  }

  @override
  String get cheaperTitle => 'Дешевле за единицу';

  @override
  String get fieldStore => 'Магазин';

  @override
  String get fieldCategory => 'Категория';

  @override
  String get fieldUnitPrice => 'Цена за единицу';

  @override
  String get about => 'О приложении';

  @override
  String appVersion(String version) {
    return 'Версия приложения $version';
  }

  @override
  String get catalogUpdated => 'Каталог загружен';

  @override
  String storesCount(int count) {
    return '$count сетей';
  }

  @override
  String cacheSchema(int version) {
    return 'Формат кэша v$version';
  }

  @override
  String get catalogSource => 'Источник данных';

  @override
  String get testBuild => 'Тестовая сборка: не для магазина.';

  @override
  String get filters => 'Фильтры';

  @override
  String get sortBy => 'Сортировка';

  @override
  String get all => 'Все';

  @override
  String get clearAll => 'Сбросить';

  @override
  String apply(int count) {
    return 'Показать $count';
  }

  @override
  String get sortSmart => 'Лучшее совпадение';

  @override
  String get sortDiscount => 'Больше скидка';

  @override
  String get sortCheapest => 'Сначала дешёвые';

  @override
  String get sortPriciest => 'Сначала дорогие';

  @override
  String get stores => 'Магазины';

  @override
  String get categories => 'Категории';

  @override
  String get discount => 'Скидка';

  @override
  String get price => 'Цена';

  @override
  String discountFrom(int percent) {
    return '$percent%+';
  }

  @override
  String get share => 'Поделиться';

  @override
  String get myList => 'Мой список';

  @override
  String get addToList => 'В список';

  @override
  String get emptyList => 'Список пуст. Добавьте предложение кнопкой +.';

  @override
  String get perChain => 'Тот же список по сетям';

  @override
  String missingItems(int count) {
    return 'нет $count';
  }

  @override
  String get clearList => 'Очистить список';

  @override
  String inList(int count) {
    return '$count в списке';
  }

  @override
  String get searchTitle => 'Поиск';

  @override
  String get recentSearches => 'Недавние запросы';

  @override
  String get clearRecent => 'Очистить';

  @override
  String get searchPrompt => 'Товар, бренд или категория';

  @override
  String get increaseQuantity => 'Увеличить количество';

  @override
  String get decreaseQuantity => 'Уменьшить количество';

  @override
  String get clearSearch => 'Очистить поиск';
}
