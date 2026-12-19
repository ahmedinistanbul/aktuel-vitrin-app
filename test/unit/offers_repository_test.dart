// ignore_for_file: public_member_api_docs
import 'dart:convert';
import 'dart:io';

import 'package:aktuel_vitrin_app/core/config.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/data/repositories/offers_repository_impl.dart';
import 'package:aktuel_vitrin_app/data/sources/offers_local_source.dart';
import 'package:aktuel_vitrin_app/data/sources/offers_remote_source.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../helpers/fixtures.dart';

void main() {
  late Directory tempDir;
  final catalog = rawCatalog([row(id: 'a-1'), row(id: 'b-2', store: 'bim')]);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('av-cache');
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  OffersRepositoryImpl buildRepository(http.Client client, {DateTime? now}) {
    return OffersRepositoryImpl(
      OffersRemoteSource(client),
      OffersLocalSource(directory: tempDir),
      () => now ?? DateTime.utc(2026, 12, 19, 12),
    );
  }

  group('OffersRepository', () {
    test('reports no data when there is no cache', () async {
      final repository = buildRepository(MockClient((_) async => http.Response('', 500)));
      final result = await repository.loadCached();
      expect(result, isA<Failure<dynamic>>());
      expect(result.failureOrNull, isA<NoDataFailure>());
    });

    test('decodes UTF-8 even when the server sends no charset', () async {
      final repository = buildRepository(
        MockClient((request) async => http.Response.bytes(utf8.encode(catalog), 200)),
      );
      final outcome = await repository.refresh();
      expect(outcome, isA<RefreshUpdated>());
      expect((outcome as RefreshUpdated).snapshot.offers.first.title, contains('Sıvı'));
    });

    test('stores the catalog and serves it from cache afterwards', () async {
      final repository = buildRepository(
        MockClient(
          (request) async =>
              http.Response.bytes(utf8.encode(catalog), 200, headers: {'etag': '"v1"'}),
        ),
      );
      final outcome = await repository.refresh();
      expect(outcome, isA<RefreshUpdated>());
      expect((outcome as RefreshUpdated).snapshot.offers.length, 2);

      final cached = await repository.loadCached();
      expect(cached.valueOrNull, isNotNull);
      expect(cached.valueOrNull!.fromCache, isTrue);
      expect(cached.valueOrNull!.offers.first.id, 'a-1');
    });

    test('sends If-None-Match and reports not-modified on 304', () async {
      String? seenEtag;
      final repository = buildRepository(
        MockClient((request) async {
          seenEtag = request.headers['If-None-Match'];
          return seenEtag == null
              ? http.Response.bytes(utf8.encode(catalog), 200, headers: {'etag': '"v1"'})
              : http.Response('', 304);
        }),
      );
      await repository.refresh();
      final second = await repository.refresh();
      expect(seenEtag, '"v1"');
      expect(second, isA<RefreshNotModified>());
    });

    test('maps a server error to ServerFailure and keeps the cache', () async {
      var calls = 0;
      final repository = buildRepository(
        MockClient((request) async {
          calls++;
          return calls == 1
              ? http.Response.bytes(utf8.encode(catalog), 200)
              : http.Response('boom', 503);
        }),
      );
      await repository.refresh();
      final failed = await repository.refresh();
      expect(failed, isA<RefreshFailed>());
      expect((failed as RefreshFailed).failure, isA<ServerFailure>());
      expect((failed.failure as ServerFailure).status, 503);
      expect((await repository.loadCached()).valueOrNull, isNotNull);
    });

    test('retries a network error before giving up', () async {
      var calls = 0;
      final repository = buildRepository(
        MockClient((request) async {
          calls++;
          throw const SocketException('offline');
        }),
      );
      final outcome = await repository.refresh();
      expect(outcome, isA<RefreshFailed>());
      expect((outcome as RefreshFailed).failure, isA<NetworkFailure>());
      expect(calls, 3, reason: 'one attempt plus two retries');
    });

    test('rejects a halved payload and keeps the last good snapshot', () async {
      var call = 0;
      final repository = buildRepository(
        MockClient((request) async {
          call++;
          final body = call == 1 ? catalog : rawCatalog([row(id: 'a-1')]);
          return http.Response.bytes(utf8.encode(body), 200, headers: {'etag': '"v$call"'});
        }),
      );
      final first = await repository.refresh();
      expect(first, isA<RefreshUpdated>());
      final second = await repository.refresh();
      expect(second, isA<RefreshFailed>());
      expect((second as RefreshFailed).failure, isA<SnapshotRejectedFailure>());
      final cached = await repository.loadCached();
      expect(cached.valueOrNull!.offers.length, 2, reason: 'last good cache survives');
    });

    test('refuses a body larger than the configured cap', () async {
      final repository = OffersRepositoryImpl(
        OffersRemoteSource(
          MockClient(
            (request) async => http.Response.bytes(
              utf8.encode(catalog),
              200,
              headers: {'content-length': '${catalog.length + 10}'},
            ),
          ),
          config: const AppConfig(maxResponseBytes: 16),
        ),
        OffersLocalSource(directory: tempDir),
      );
      final outcome = await repository.refresh();
      expect(outcome, isA<RefreshFailed>());
      expect((outcome as RefreshFailed).failure, isA<ServerFailure>());
      expect((outcome.failure as ServerFailure).status, 413);
    });

    test('discards a corrupt cache instead of crashing', () async {
      final local = OffersLocalSource(directory: tempDir);
      await local.write(
        CachedSnapshot(raw: 'not json', etag: null, fetchedAt: DateTime.utc(2026, 12, 19)),
      );
      final repository = OffersRepositoryImpl(
        OffersRemoteSource(MockClient((_) async => http.Response('', 500))),
        local,
      );
      final result = await repository.loadCached();
      expect(result.failureOrNull, isA<CacheFailure>());
      expect(await local.read(), isNull);
    });
  });
}
