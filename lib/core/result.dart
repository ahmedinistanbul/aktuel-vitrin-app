/// A value that is either a success payload or a typed failure.
sealed class Result<T> {
  /// Const base constructor for subclasses.
  const Result();

  /// The payload when this result is a [Success], otherwise `null`.
  T? get valueOrNull => switch (this) {
    Success<T>(:final value) => value,
    Failure<T>() => null,
  };

  /// The failure when this result is a [Failure], otherwise `null`.
  AppFailure? get failureOrNull => switch (this) {
    Success<T>() => null,
    Failure<T>(:final failure) => failure,
  };

  /// Whether this result carries a payload.
  bool get isSuccess => this is Success<T>;
}

/// A result carrying [value].
final class Success<T> extends Result<T> {
  /// Creates a successful result.
  const Success(this.value);

  /// The payload.
  final T value;
}

/// A result carrying [failure].
final class Failure<T> extends Result<T> {
  /// Creates a failed result.
  const Failure(this.failure);

  /// What went wrong.
  final AppFailure failure;
}

/// Every failure the app can show a user, in one closed hierarchy.
sealed class AppFailure implements Exception {
  /// Creates a failure with a stable [code] used by tests and logs.
  const AppFailure(this.code);

  /// Stable machine-readable identifier, never shown to a user.
  final String code;
}

/// The device is offline or the host is unreachable.
final class NetworkFailure extends AppFailure {
  /// Creates a network failure.
  const NetworkFailure() : super('network');
}

/// The request exceeded its timeout.
final class TimeoutFailure extends AppFailure {
  /// Creates a timeout failure.
  const TimeoutFailure() : super('timeout');
}

/// The server answered with a non-success status.
final class ServerFailure extends AppFailure {
  /// Creates a server failure carrying the HTTP [status].
  const ServerFailure(this.status) : super('server');

  /// The HTTP status code returned by the server.
  final int status;
}

/// The payload could not be parsed into entities.
final class ParseFailure extends AppFailure {
  /// Creates a parse failure.
  const ParseFailure() : super('parse');
}

/// The local cache could not be read or written.
final class CacheFailure extends AppFailure {
  /// Creates a cache failure.
  const CacheFailure() : super('cache');
}

/// The downloaded catalog failed the sanity gate and was not stored.
final class SnapshotRejectedFailure extends AppFailure {
  /// Creates a rejection failure carrying the [reason] code.
  const SnapshotRejectedFailure(this.reason) : super('snapshot-rejected');

  /// Machine-readable rejection reason, for example `countDrop`.
  final String reason;
}

/// There is neither network data nor a usable cache.
final class NoDataFailure extends AppFailure {
  /// Creates a no-data failure.
  const NoDataFailure() : super('no-data');
}
