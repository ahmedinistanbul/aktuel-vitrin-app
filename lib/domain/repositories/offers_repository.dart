import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';

/// The outcome of asking the network for a newer catalog.
sealed class RefreshOutcome {
  /// Const base constructor for subclasses.
  const RefreshOutcome();
}

/// A newer catalog was downloaded and stored.
final class RefreshUpdated extends RefreshOutcome {
  /// Creates an updated outcome.
  const RefreshUpdated(this.snapshot);

  /// The freshly downloaded catalog.
  final OffersSnapshot snapshot;
}

/// The server confirmed the cached catalog is still current (HTTP 304).
final class RefreshNotModified extends RefreshOutcome {
  /// Creates a not-modified outcome.
  const RefreshNotModified(this.checkedAt);

  /// When the server was last asked.
  final DateTime checkedAt;
}

/// The refresh attempt failed; any cached catalog remains usable.
final class RefreshFailed extends RefreshOutcome {
  /// Creates a failed outcome.
  const RefreshFailed(this.failure);

  /// Why the refresh failed.
  final AppFailure failure;
}

/// Reads the offers catalog, cache first.
abstract interface class OffersRepository {
  /// Returns the catalog stored on disk, if any.
  Future<Result<OffersSnapshot>> loadCached();

  /// Asks the server for the catalog, sending the stored ETag when available.
  Future<RefreshOutcome> refresh();
}
