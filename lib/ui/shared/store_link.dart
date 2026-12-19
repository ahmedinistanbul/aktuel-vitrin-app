import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a store page in the external browser, after validating the URL.
///
/// The URL comes from the catalog payload, which is data, not a trusted command:
/// only `https` is accepted, and only on a known store domain or the offers site.
/// Anything else is dropped instead of launched.
abstract final class StoreLink {
  /// The offers site, which is always an acceptable destination.
  static const String siteHost = 'aktuel-vitrin.pages.dev';

  /// Store domains the catalog publishes product pages on.
  static const Set<String> storeHosts = {
    'www.sokmarket.com.tr',
    'sokmarket.com.tr',
    'www.bim.com.tr',
    'bim.com.tr',
    'www.migros.com.tr',
    'www.migrosone.com',
    'www.a101.com.tr',
    'www.carrefoursa.com',
    'www.rossmann.com.tr',
    'www.gratis.com',
    'www.watsons.com.tr',
    'www.mopas.com.tr',
    'www.hakmarexpress.com.tr',
    'www.bizimtoptan.com.tr',
    'www.macrocenter.com.tr',
    'www.teknosa.com',
    'www.vatanbilgisayar.com',
    'www.ikea.com.tr',
    'www.happycenter.com.tr',
    'www.tarimkredi.org.tr',
    'www.kimmarket.com.tr',
    'www.gurmar.com.tr',
    'www.yunusmarket.com.tr',
  };

  /// Whether [raw] may be opened.
  static bool isAllowed(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) return false;
    final host = uri.host.toLowerCase();
    return host == siteHost ||
        storeHosts.contains(host) ||
        host.endsWith('.aktuel-vitrin.pages.dev');
  }

  /// Opens [raw] in the external browser. Returns false when it was refused.
  static Future<bool> open(String raw, BuildContext context) async {
    if (!isAllowed(raw)) {
      await HapticFeedback.lightImpact();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Link not allowed')));
      }
      return false;
    }
    return launchUrl(Uri.parse(raw), mode: LaunchMode.externalApplication);
  }
}
