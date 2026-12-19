// ignore_for_file: public_member_api_docs
import 'dart:async';
import 'dart:convert';

import 'package:aktuel_vitrin_app/core/config.dart';
import 'package:aktuel_vitrin_app/data/sources/offers_remote_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _config = AppConfig(
  retryDelays: [Duration(milliseconds: 1), Duration(milliseconds: 1)],
  totalTimeout: Duration(milliseconds: 150),
);

void main() {
  group('OffersRemoteSource', () {
    test('retries 5xx and succeeds on the third attempt', () async {
      var calls = 0;
      final source = OffersRemoteSource(
        MockClient((request) async {
          calls++;
          if (calls < 3) return http.Response('boom', 503);
          return http.Response.bytes(utf8.encode('[]'), 200, headers: {'etag': '"v"'});
        }),
        config: _config,
      );
      final response = await source.fetch();
      expect(calls, 3);
      expect(response, isA<RemoteBody>());
      expect((response as RemoteBody).etag, '"v"');
    });

    test('does not retry 404', () async {
      var calls = 0;
      final source = OffersRemoteSource(
        MockClient((request) async {
          calls++;
          return http.Response('missing', 404);
        }),
        config: _config,
      );
      await expectLater(source.fetch(), throwsA(isA<CatalogStatusException>()));
      expect(calls, 1);
    });

    test('times out when the server sends headers and then goes quiet', () async {
      final controllers = <StreamController<List<int>>>[];
      final source = OffersRemoteSource(
        MockClient.streaming((request, bodyStream) async {
          // A fresh stream per attempt: headers arrive, then nothing is ever sent.
          final controller = StreamController<List<int>>();
          controllers.add(controller);
          return http.StreamedResponse(controller.stream, 200, headers: {'etag': '"v"'});
        }),
        config: _config,
      );
      await expectLater(source.fetch(), throwsA(isA<TimeoutException>()));
      expect(controllers.length, 3, reason: 'every attempt timed out and was retried');
      for (final controller in controllers) {
        await controller.close();
      }
    });

    test('returns not-modified on 304 without reading a body', () async {
      final source = OffersRemoteSource(
        MockClient((request) async => http.Response('', 304)),
        config: _config,
      );
      expect(await source.fetch(etag: '"v"'), isA<RemoteNotModified>());
    });

    test('rejects a body over the cap without retrying', () async {
      var calls = 0;
      final source = OffersRemoteSource(
        MockClient((request) async {
          calls++;
          return http.Response('x' * 100, 200);
        }),
        config: const AppConfig(maxResponseBytes: 10, retryDelays: [Duration(milliseconds: 1)]),
      );
      await expectLater(source.fetch(), throwsA(isA<ResponseTooLargeException>()));
      expect(calls, 1);
    });
  });
}
