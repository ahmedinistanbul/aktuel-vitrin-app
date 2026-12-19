import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';

/// The screen-level state of the offers list.
sealed class OffersState {
  /// Const base constructor for subclasses.
  const OffersState();
}

/// The first catalog load is in flight and nothing is on screen yet.
final class OffersLoading extends OffersState {
  /// Creates a loading state.
  const OffersLoading();
}

/// A catalog is on screen; [refreshing] tells whether a refresh is in flight.
final class OffersReady extends OffersState {
  /// Creates a ready state.
  const OffersReady({
    required this.offers,
    required this.searchIndex,
    required this.searchIndexById,
    required this.fetchedAt,
    required this.fromCache,
    this.refreshing = false,
  });

  /// Offers in publication order.
  final List<Offer> offers;

  /// Lowercased search haystacks, parallel to [offers].
  final List<String> searchIndex;

  /// The same haystacks keyed by offer id, built once when the catalog loads so
  /// a rebuild never has to zip two 9,254-row lists together again.
  final Map<String, String> searchIndexById;

  /// When this catalog was downloaded.
  final DateTime fetchedAt;

  /// Whether this catalog came from disk.
  final bool fromCache;

  /// Whether a network refresh is in flight.
  final bool refreshing;
}

/// Nothing could be loaded and there is no cache to fall back on.
final class OffersFailed extends OffersState {
  /// Creates a failure state.
  const OffersFailed(this.failure);

  /// Why loading failed.
  final AppFailure failure;
}
