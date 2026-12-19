// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/ui/shared/bidi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Bidi', () {
    test('wraps a Latin run in isolates so it keeps its order in Arabic text', () {
      final wrapped = Bidi.isolate('Peros Sıvı Bakım Deterjanı 4 L');
      expect(wrapped.startsWith(Bidi.fsi), isTrue);
      expect(wrapped.endsWith(Bidi.pdi), isTrue);
      expect(wrapped.contains('4 L'), isTrue);
    });

    test('leaves an empty string alone', () {
      expect(Bidi.isolate(''), '');
    });
  });
}
