/// Category labels and the raw-value map the site uses, bundled as a fallback.
///
/// English labels cover every canonical slug the catalog publishes; Arabic and
/// Turkish cover the sixteen slugs in use and fall back to English for the rest.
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
    'baby-kids': 'Baby & kids',
    'bakery': 'Bakery',
    'cleaning': 'Cleaning',
    'clothing': 'Clothing',
    'dairy-breakfast': 'Dairy & breakfast',
    'drinks': 'Drinks',
    'electronics': 'Electronics',
    'frozen': 'Frozen',
    'fruits-vegetables': 'Fruits & vegetables',
    'home-living': 'Home & living',
    'meat-deli': 'Meat & deli',
    'other': 'Other',
    'pantry': 'Pantry',
    'paper': 'Paper',
    'personal-care': 'Personal care',
    'pets': 'Pet',
    'ready-food': 'Ready food',
    'snacks': 'Snacks',
    'stationery': 'Stationery & toys',
    'supplements': 'Supplements',
  };

  static const Map<String, String> _ar = {
    'baby-kids': 'أطفال',
    'cleaning': 'تنظيف',
    'dairy-breakfast': 'ألبان وفطور',
    'drinks': 'مشروبات',
    'electronics': 'إلكترونيات',
    'bakery': 'مخبوزات',
    'clothing': 'ملابس',
    'paper': 'ورقيات',
    'ready-food': 'أكل جاهز',
    'supplements': 'مكمّلات غذائية',
    'frozen': 'مجمدات',
    'fruits-vegetables': 'فواكه وخضروات',
    'home-living': 'المنزل',
    'meat-deli': 'لحوم',
    'other': 'أخرى',
    'pantry': 'مؤونة',
    'personal-care': 'عناية شخصية',
    'pets': 'حيوانات أليفة',
    'snacks': 'وجبات خفيفة',
    'stationery': 'قرطاسية وألعاب',
  };

  static const Map<String, String> _tr = {
    'baby-kids': 'Bebek',
    'cleaning': 'Temizlik',
    'dairy-breakfast': 'Süt & kahvaltı',
    'drinks': 'İçecek',
    'electronics': 'Elektronik',
    'bakery': 'Fırın & pastane',
    'clothing': 'Giyim',
    'paper': 'Kağıt ürünleri',
    'ready-food': 'Hazır yemek',
    'supplements': 'Takviye gıda',
    'frozen': 'Dondurulmuş',
    'fruits-vegetables': 'Meyve & sebze',
    'home-living': 'Ev & yaşam',
    'meat-deli': 'Et',
    'other': 'Diğer',
    'pantry': 'Gıda',
    'personal-care': 'Kişisel bakım',
    'pets': 'Evcil hayvan',
    'snacks': 'Atıştırmalık',
    'stationery': 'Kırtasiye & oyuncak',
  };
}
