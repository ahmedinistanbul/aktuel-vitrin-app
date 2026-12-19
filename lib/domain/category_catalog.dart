/// Category display names per locale, with an English fallback.
///
/// English covers all 59 slugs published on 2026-12-19; Arabic and Turkish cover
/// the ten largest categories and fall back to English for the rest.
abstract final class CategoryCatalog {
  /// Localized label for [slug] in [languageCode].
  static String labelOf(String slug, String languageCode) {
    final table = switch (languageCode) {
      'ar' => _ar,
      'tr' => _tr,
      _ => const <String, String>{},
    };
    return table[slug] ?? _en[slug] ?? slug;
  }

  static const Map<String, String> _en = {
    'personal-care': 'Personal care',
    'other': 'Other',
    'snacks': 'Snacks',
    'pantry': 'Pantry',
    'drinks': 'Drinks',
    'dairy-breakfast': 'Dairy & breakfast',
    'home-living': 'Home & living',
    'baby-kids': 'Baby & kids',
    'meat-deli': 'Meat deli',
    'cleaning': 'Cleaning',
    'fruits-vegetables': 'Fruits & vegetables',
    'pets': 'Pets',
    'clothing': 'Clothing',
    'supplements': 'Supplements',
    'ready-food': 'Ready food',
    'bakery': 'Bakery',
    'paper': 'Paper',
    'frozen': 'Frozen',
    'İçecekler': 'İçecekler',
    'Kağıt Kozmetik': 'Kağıt kozmetik',
    'Tablet': 'Tablet',
    'Bebek Ürünleri': 'Bebek ürünleri',
    'Temizlik Ürünleri': 'Temizlik ürünleri',
    'Süt Kahvaltılık': 'Süt kahvaltılık',
    'Temel Gıda': 'Temel gıda',
    'Kırmızı Beyaz Et': 'Kırmızı beyaz et',
    'Monitör': 'Monitör',
    'Notebook': 'Notebook',
    'Dondurma': 'Dondurma',
    'Ekran Kartı': 'Ekran kartı',
    'Elektrikli Süpürge': 'Elektrikli süpürge',
    'Cep Telefonu': 'Cep telefonu',
    'Glütensiz Ürünler': 'Glütensiz ürünler',
    'Gıda Dışı': 'Gıda dışı',
    'Kitap, Kırtasiye, Oyuncak': 'Kitap, kırtasiye, oyuncak',
    'Mouse': 'Mouse',
    'Televizyon': 'Televizyon',
    'Meyve Sebze': 'Meyve sebze',
    'Kahve Makinesi': 'Kahve makinesi',
    'Buzdolabı': 'Buzdolabı',
    'Bilgisayar & Tablet': 'Bilgisayar & tablet',
    'Çevre Birimleri': 'Çevre birimleri',
    'Ütü, Ütü Masası': 'Ütü, ütü masası',
    'Bluetooth Kulaklık': 'Bluetooth kulaklık',
    'Bluetooth Hoparlör': 'Bluetooth hoparlör',
    'Televizyon, Ses ve Görüntü Sistemleri': 'Televizyon, ses ve görüntü sistemleri',
    'Bulaşık Makinesi': 'Bulaşık makinesi',
    'Süt Ürünleri': 'Süt ürünleri',
    'Atıştırmalık': 'Atıştırmalık',
    'Kurutma Makinesi': 'Kurutma makinesi',
    'Hava Temizleyici & Nemlendirici ve Filtreleri':
        'Hava temizleyici & nemlendirici ve filtreleri',
    'Fırın': 'Fırın',
    'Derin Dondurucu': 'Derin dondurucu',
    'Pet Shop': 'Pet shop',
    'Ev, Yaşam': 'Ev, yaşam',
    'Çamaşır Makinesi': 'Çamaşır makinesi',
    'Ankastre ve Set': 'Ankastre ve set',
    'Tablet Kalemi': 'Tablet kalemi',
    'iPhone 16e': 'Iphone 16e',
  };

  static const Map<String, String> _ar = {
    'fruits-vegetables': 'فواكه وخضروات',
    'dairy-breakfast': 'ألبان وفطور',
    'personal-care': 'عناية شخصية',
    'home-living': 'المنزل',
    'baby-kids': 'أطفال',
    'other': 'أخرى',
    'snacks': 'وجبات خفيفة',
    'pantry': 'مؤونة',
    'drinks': 'مشروبات',
    'cleaning': 'تنظيف',
  };

  static const Map<String, String> _tr = {
    'fruits-vegetables': 'Meyve & sebze',
    'dairy-breakfast': 'Süt & kahvaltı',
    'personal-care': 'Kişisel bakım',
    'home-living': 'Ev & yaşam',
    'baby-kids': 'Bebek',
    'other': 'Diğer',
    'snacks': 'Atıştırmalık',
    'pantry': 'Gıda',
    'drinks': 'İçecek',
    'cleaning': 'Temizlik',
  };
}
