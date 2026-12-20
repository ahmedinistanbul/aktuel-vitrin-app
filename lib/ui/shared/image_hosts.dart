/// Hosts the app will load product images from.
///
/// Generated from every image host in the live catalog on 2026-12-19. Any image
/// URL whose host is not in this set is replaced by a placeholder, so a hostile
/// payload cannot make the app fetch from an arbitrary server.
abstract final class ImageHosts {
  /// Allowed image hosts.
  static const Set<String> allowed = {
    'api.gratis.retter.io',
    'cdn.rossmann.com.tr',
    'cdn.vatanbilgisayar.com',
    'cdn1.bim.com.tr',
    'cdn2.a101.com.tr',
    'cdnprod.mopas.com.tr',
    'd2gyz7bkxfiwzi.cloudfront.net',
    'eticaret.s3.us-east-1.amazonaws.com',
    'image-ikea.mncdn.com',
    'images.ceptesok.com',
    'images.csfour.com',
    'images.migrosone.com',
    'img-bizimtoptan.mncdn.com',
    'reimg-teknosa-cloud-prod.mncdn.com',
    'static.happycenter.com.tr',
    'www.hakmarexpress.com',
    'www.tkkoop.com.tr',
    'www.watsons.com.tr',
    'yunusb2c.b-cdn.net',
  };

  /// The site's own image endpoint, when the pipeline routes a chain's pictures
  /// through the worker instead of the chain's CDN.
  ///
  /// Taken from `CHAT_API` in the site's `build.mjs`, which is what the built
  /// page carries as `data-api`, not from a guess.
  static const String proxyHost = 'aktuel-vitrin-api.ahmedinistanbul.workers.dev';

  /// Path the proxy serves images under.
  static const String proxyPathPrefix = '/img/';

  /// Whether [url] may be loaded as a product image.
  ///
  /// The proxy is allowed by path, not wholesale: the worker answers other
  /// routes too, and a host-wide grant would let any image URL on it reach
  /// whatever those routes return.
  static bool isAllowed(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return false;
    if (allowed.contains(uri.host)) return true;
    if (uri.host != proxyHost) return false;
    // `/img/<chain>/<file>` and `/img?u=<encoded>` both count: the path is the
    // endpoint either way, and nothing else on the worker does.
    return uri.path == '/img' || uri.path.startsWith(proxyPathPrefix);
  }
}
