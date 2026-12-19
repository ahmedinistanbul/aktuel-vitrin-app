import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:aktuel_vitrin_app/core/clock.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/data/models/snapshot_parser.dart';
import 'package:aktuel_vitrin_app/data/models/snapshot_validation.dart';
import 'package:aktuel_vitrin_app/data/sources/offers_local_source.dart';
import 'package:aktuel_vitrin_app/data/sources/offers_remote_source.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';

/// Cache-first repository over the published catalog snapshot.
final class OffersRepositoryImpl implements OffersRepository {
  /// Creates the repository.
  OffersRepositoryImpl(this._remote, this._local, [this._clock = systemNow]);

  final OffersRemoteSource _remote;
  final OffersLocalSource _local;
  final Clock _clock;

  @override
  Future<Result<OffersSnapshot>> loadCached() async {
    final cached = await _local.read();
    if (cached == null) return const Failure<OffersSnapshot>(NoDataFailure());
    try {
      final snapshot = await _parse(cached.raw, cached.fetchedAt, fromCache: true);
      return Success<OffersSnapshot>(snapshot);
    } on FormatException {
      await _local.clear();
      return const Failure<OffersSnapshot>(CacheFailure());
    }
  }

  @override
  Future<RefreshOutcome> refresh() async {
    final cached = await _local.read();
    try {
      final response = await _remote.fetch(etag: cached?.etag);
      if (response is RemoteNotModified && cached != null) {
        return RefreshNotModified(_clock());
      }
      if (response is! RemoteBody) {
        return const RefreshFailed(NoDataFailure());
      }
      final fetchedAt = _clock();
      final snapshot = await _parse(response.raw, fetchedAt, fromCache: false);
      final rejection = SnapshotValidation.check(snapshot.offers, previousCount: cached?.count);
      if (rejection != null) {
        return RefreshFailed(SnapshotRejectedFailure(rejection.name));
      }
      await _local.write(
        CachedSnapshot(
          raw: response.raw,
          etag: response.etag,
          fetchedAt: fetchedAt,
          count: snapshot.offers.length,
        ),
      );
      return RefreshUpdated(snapshot);
    } on TimeoutException {
      return const RefreshFailed(TimeoutFailure());
    } on SocketException {
      return const RefreshFailed(NetworkFailure());
    } on ResponseTooLargeException {
      return const RefreshFailed(ServerFailure(413));
    } on CatalogStatusException catch (error) {
      return RefreshFailed(ServerFailure(error.status));
    } on HttpException {
      return const RefreshFailed(NetworkFailure());
    } on FormatException {
      return const RefreshFailed(ParseFailure());
    }
  }

  Future<OffersSnapshot> _parse(String raw, DateTime fetchedAt, {required bool fromCache}) {
    // Parsing and index building run off the UI isolate.
    return Isolate.run(() => parseSnapshot(raw, fetchedAt, fromCache: fromCache));
  }
}
