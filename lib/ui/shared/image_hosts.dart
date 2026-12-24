/// Hosts the app will load product images from.
///
/// Generated from every image host in the live catalog on 2026-12-24. Any image
/// URL whose host is not in this set is replaced by a placeholder, so a hostile
/// payload cannot make the app fetch from an arbitrary server.
abstract final class ImageHosts {
  /// Allowed image hosts.
  static const Set<String> allowed = {
    'afb801-flormar.akinoncloudcdn.com',
    'api.gratis.retter.io',
    'cdn.karaca.com',
    'cdn.rossmann.com.tr',
    'cdn.vatanbilgisayar.com',
    'cdn1.bim.com.tr',
    'cdn1.csfour.com',
    'cdn2.a101.com.tr',
    'cdnprod.mopas.com.tr',
    'd2gyz7bkxfiwzi.cloudfront.net',
    'eticaret.s3.us-east-1.amazonaws.com',
    'iis-akakce.akamaized.net',
    'image-ikea.mncdn.com',
    'images.cagri.com',
    'images.ceptesok.com',
    'images.csfour.com',
    'images.migrosone.com',
    'img-bizimtoptan.mncdn.com',
    'kozmetik.avon.com.tr',
    'medias.yvesrocher.com.tr',
    'reimg-teknosa-cloud-prod.mncdn.com',
    'static.happycenter.com.tr',
    'www.hakmarexpress.com',
    'www.tkkoop.com.tr',
    'www.watsons.com.tr',
    'yunusb2c.b-cdn.net',
  };

  /// Whether [url] may be loaded as a product image.
  static bool isAllowed(String url) {
    final host = Uri.tryParse(url)?.host;
    return host != null && allowed.contains(host);
  }
}
