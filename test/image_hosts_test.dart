import 'package:aktuel_vitrin_app/ui/shared/image_hosts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ImageHosts.isAllowed', () {
    test('allows a chain CDN that the catalog publishes', () {
      expect(ImageHosts.isAllowed('https://images.migrosone.com/x/1.jpg'), isTrue);
      expect(ImageHosts.isAllowed('https://cdn.rossmann.com.tr/a.png'), isTrue);
    });

    test('refuses a host the catalog never publishes', () {
      expect(ImageHosts.isAllowed('https://evil.example.com/x.jpg'), isFalse);
    });

    test('refuses a malformed or empty url', () {
      expect(ImageHosts.isAllowed(''), isFalse);
      expect(ImageHosts.isAllowed('not a url'), isFalse);
    });
  });
}
