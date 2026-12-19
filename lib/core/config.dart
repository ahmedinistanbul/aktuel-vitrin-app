/// Compile-time configuration. Nothing secret belongs here.
final class AppConfig {
  /// Creates the configuration used by the running app.
  const AppConfig({
    this.offersUrl = defaultOffersUrl,
    this.connectTimeout = const Duration(seconds: 10),
    this.totalTimeout = const Duration(seconds: 25),
    this.retryDelays = const [Duration(milliseconds: 400), Duration(milliseconds: 1200)],
  });

  /// The catalog snapshot published by the offers site.
  static const String defaultOffersUrl = 'https://aktuel-vitrin.pages.dev/data/page.json';

  /// Absolute URL of the catalog snapshot.
  final String offersUrl;

  /// Timeout for establishing a connection.
  final Duration connectTimeout;

  /// Timeout for a whole request, including body download.
  final Duration totalTimeout;

  /// Backoff delays between retry attempts; length is the retry count.
  final List<Duration> retryDelays;
}
