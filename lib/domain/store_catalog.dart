/// Display metadata for the store slugs published by the offers site.
///
/// Generated from the live `/data/offers.json` `sources[]` array on 2026-12-19;
/// a contract test fails when the site publishes a slug this table does not know.
abstract final class StoreCatalog {
  /// Store slug to display name, exactly as the site publishes it.
  static const Map<String, String> names = {
    'happy': 'Happy Center',
    'sok': 'Şok',
    'bizimtoptan': 'Bizim Toptan',
    'bim': 'BİM',
    'gratis': 'Gratis',
    'hakmarexpress': 'Hakmar Express',
    'migros': 'Migros',
    'mopas': 'Mopaş',
    'rossmann': 'Rossmann',
    'vatan': 'Vatan Bilgisayar',
    'watsons': 'Watsons',
    'a101': 'A101',
    'carrefoursa': 'CarrefourSA',
    'teknosa': 'Teknosa',
    'kimmarket': 'Kim Market',
    'tarimkredi': 'Tarım Kredi',
    'gurmar': 'Gürmar',
    'ikea': 'IKEA',
    'macrocenter': 'Macrocenter',
    'yunus': 'Yunus Market',
    // Added 2026-12-24, when the catalog grew to 24 image hosts and 19,178 offers.
    'avon': 'Avon',
    'yvesrocher': 'Yves Rocher',
    'cagri': 'Çağrı',
    'decathlon': 'Decathlon',
    'flormar': 'Flormar',
    'karaca': 'Karaca',
    'koctas': 'Koçtaş',
    'mediamarkt': 'MediaMarkt',
    'metro': 'Metro',
    'onurmarket': 'Onur Market',
  };

  /// Display name for [slug], falling back to the slug itself.
  static String nameOf(String slug) => names[slug] ?? slug;
}
