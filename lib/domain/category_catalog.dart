/// Category labels and the raw-value map the site uses, bundled as a fallback.
///
/// Labels are copied from the site's own `pipeline/taxonomy.mjs` CATEGORIES table
/// (ar/en/tr for all twenty-one slugs) so the app and the website say the same words.
///
/// `_rawToCanonical` is copied from the website's `pipeline/taxonomy.mjs`
/// (RAW_CATEGORY_MAP, 40 entries, read from the site repository on 2026-12-19),
/// because raw Turkish category values still appear on 525 live offers (39 distinct
/// values measured on 2026-12-19 with `jq '[.[].category]|unique' /tmp/page.json`). The app
/// must show the same aisle the website shows, not a Turkish string.
abstract final class CategoryCatalog {
  /// Maps a raw Turkish category value published by a chain to a canonical slug.
  static const Map<String, String> rawToCanonical = {
    'İçecekler': 'drinks',
    'Meyve Sebze': 'fruits-vegetables',
    'Süt Ürünleri': 'dairy-breakfast',
    'Süt Kahvaltılık': 'dairy-breakfast',
    'Kırmızı Beyaz Et': 'meat-deli',
    'Temel Gıda': 'pantry',
    'Glütensiz Ürünler': 'pantry',
    'Atıştırmalık': 'snacks',
    'Dondurma': 'frozen',
    'Kağıt Kozmetik': 'personal-care',
    'Bebek Ürünleri': 'baby-kids',
    'Temizlik Ürünleri': 'cleaning',
    'Pet Shop': 'pets',
    'Ev, Yaşam': 'home-living',
    'Gıda Dışı': 'other',
    'Kitap, Kırtasiye, Oyuncak': 'stationery',
    'Tablet': 'electronics',
    'Tablet Kalemi': 'electronics',
    'Monitör': 'electronics',
    'Notebook': 'electronics',
    'Ekran Kartı': 'electronics',
    'Mouse': 'electronics',
    'Çevre Birimleri': 'electronics',
    'Bilgisayar & Tablet': 'electronics',
    'Cep Telefonu': 'electronics',
    'iPhone 16e': 'electronics',
    'Televizyon': 'electronics',
    'Televizyon, Ses ve Görüntü Sistemleri': 'electronics',
    'Bluetooth Kulaklık': 'electronics',
    'Bluetooth Hoparlör': 'electronics',
    'Elektrikli Süpürge': 'electronics',
    'Kahve Makinesi': 'electronics',
    'Buzdolabı': 'electronics',
    'Derin Dondurucu': 'electronics',
    'Bulaşık Makinesi': 'electronics',
    'Çamaşır Makinesi': 'electronics',
    'Kurutma Makinesi': 'electronics',
    'Ankastre ve Set': 'electronics',
    'Ütü, Ütü Masası': 'electronics',
    'Hava Temizleyici & Nemlendirici ve Filtreleri': 'electronics',
    // Not in the site's map: the site files unknown raw values under 'other', and
    // the app follows the site rather than inventing a different aisle.
    'Fırın': 'other',
  };

  /// Canonical slug for a category value, raw or already canonical.
  static String canonical(String value) {
    final mapped = rawToCanonical[value];
    if (mapped != null) return mapped;
    // The site's rule: anything that is not one of its slugs is filed under 'other'.
    return RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(value) ? value : 'other';
  }

  /// Whether the app has a real label for [value], rather than a prettified slug.
  ///
  /// `canonical` and `labelOf` never fail: an unknown slug passes through and
  /// comes back title-cased, which is how `toys` rendered as English "Toys"
  /// inside an Arabic interface with 499 live offers behind it. A guard has to
  /// ask this, not "is the label non-empty".
  static bool knows(String value) => _en.containsKey(canonical(value));

  /// Localized label for a category value (raw or canonical) in [languageCode].
  static String labelOf(String value, String languageCode) {
    final slug = canonical(value);
    final table = switch (languageCode) {
      'ar' => _ar,
      'tr' => _tr,
      _ => const <String, String>{},
    };
    return table[slug] ?? _en[slug] ?? _prettify(slug);
  }

  static String _prettify(String slug) {
    if (slug.isEmpty) return '';
    final words = slug.replaceAll('-', ' ').split(' ');
    return words.map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
  }

  static const Map<String, String> _en = {
    'fruits-vegetables': 'Fruit & Veg',
    'meat-deli': 'Meat & Deli',
    'dairy-breakfast': 'Dairy & Breakfast',
    'bakery': 'Bakery',
    'frozen': 'Frozen',
    'pantry': 'Pantry & Cooking',
    'snacks': 'Snacks & Sweets',
    'drinks': 'Drinks',
    'supplements': 'Supplements',
    'personal-care': 'Personal Care',
    'baby-kids': 'Baby & Kids',
    'cleaning': 'Cleaning',
    'paper': 'Paper & Tissue',
    'pets': 'Pets',
    'clothing': 'Clothing',
    'home-living': 'Home & Living',
    'ready-food': 'Ready Food',
    'electronics': 'Electronics',
    'stationery': 'Stationery',
    'toys': 'Toys',
    'other': 'Other Offers',
  };

  static const Map<String, String> _ar = {
    'fruits-vegetables': 'خضار وفواكه',
    'meat-deli': 'لحوم ومصنّعات',
    'dairy-breakfast': 'ألبان وإفطار',
    'bakery': 'مخبوزات',
    'frozen': 'مجمّدات',
    'pantry': 'مواد أساسية',
    'snacks': 'سناكس وحلويات',
    'drinks': 'مشروبات',
    'supplements': 'مكمّلات غذائية',
    'personal-care': 'عناية شخصية',
    'baby-kids': 'أطفال',
    'cleaning': 'تنظيف',
    'paper': 'ورقيات',
    'pets': 'حيوانات أليفة',
    'clothing': 'ملابس',
    'home-living': 'منزل ومعيشة',
    'ready-food': 'وجبات جاهزة',
    'electronics': 'إلكترونيات',
    'stationery': 'قرطاسية',
    'toys': 'ألعاب',
    'other': 'عروض أخرى',
  };

  static const Map<String, String> _tr = {
    'fruits-vegetables': 'Meyve ve Sebze',
    'meat-deli': 'Et ve Şarküteri',
    'dairy-breakfast': 'Süt ve Kahvaltılık',
    'bakery': 'Fırın',
    'frozen': 'Dondurulmuş',
    'pantry': 'Yemeklik',
    'snacks': 'Atıştırmalık',
    'drinks': 'İçecek',
    'supplements': 'Takviye',
    'personal-care': 'Kişisel Bakım',
    'baby-kids': 'Anne & Bebek',
    'cleaning': 'Temizlik',
    'paper': 'Kağıt Ürünler',
    'pets': 'Evcil Dostlar',
    'clothing': 'Giyim',
    'home-living': 'Ev ve Yaşam',
    'ready-food': 'Hazır Yemek',
    'electronics': 'Elektronik',
    'stationery': 'Kırtasiye',
    'toys': 'Oyuncak',
    'other': 'Diğer',
  };
}
