import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aktuel_vitrin_app/core/config.dart';
import 'package:http/http.dart' as http;

/// The response body exceeded [AppConfig.maxResponseBytes].
final class ResponseTooLargeException implements Exception {
  /// Creates the exception for [bytes] received.
  const ResponseTooLargeException(this.bytes);

  /// Bytes read before the request was abandoned.
  final int bytes;
}

/// The server answered with a status outside 200-299 and 304.
final class CatalogStatusException implements Exception {
  /// Creates the exception for [status].
  const CatalogStatusException(this.status);

  /// The HTTP status the server returned.
  final int status;
}

/// The result of a conditional GET against the catalog endpoint.
sealed class RemoteResponse {
  /// Const base constructor for subclasses.
  const RemoteResponse();
}

/// The server sent a new catalog body.
final class RemoteBody extends RemoteResponse {
  /// Creates a body response.
  const RemoteBody(this.raw, this.etag);

  /// The raw JSON text.
  final String raw;

  /// The ETag to send on the next conditional request, when the server sent one.
  final String? etag;
}

/// The server confirmed the cached copy is current.
final class RemoteNotModified extends RemoteResponse {
  /// Creates a not-modified response.
  const RemoteNotModified();
}

/// Fetches the catalog over HTTP with timeouts, retries and conditional requests.
final class OffersRemoteSource {
  /// Creates the source.
  OffersRemoteSource(this._client, {this.config = const AppConfig()});

  final http.Client _client;

  /// The configuration driving URL, timeouts and retries.
  final AppConfig config;

  /// Downloads the catalog, sending [etag] as `If-None-Match` when provided.
  ///
  /// Throws [SocketException], [TimeoutException] or [HttpException] on failure;
  /// the repository maps those to user-facing failures.
  Future<RemoteResponse> fetch({String? etag}) async {
    Object? lastError;
    for (var attempt = 0; attempt <= config.retryDelays.length; attempt++) {
      if (attempt > 0) await Future<void>.delayed(config.retryDelays[attempt - 1]);
      try {
        return await _attempt(etag);
      } on http.ClientException catch (error) {
        lastError = error;
      } on SocketException catch (error) {
        lastError = error;
      } on TimeoutException catch (error) {
        lastError = error;
      } on HttpException catch (error) {
        lastError = error;
      } on CatalogStatusException catch (error) {
        // 4xx is the server saying no; 5xx is worth another attempt.
        if (error.status < 500) rethrow;
        lastError = error;
      }
    }
    throw lastError is Exception ? lastError : const SocketException('catalog fetch failed');
  }

  Future<RemoteResponse> _attempt(String? etag) async {
    final request = http.Request('GET', Uri.parse(config.offersUrl))
      ..headers['Accept'] = 'application/json'
      ..headers['Accept-Encoding'] = 'gzip'
      ..headers['User-Agent'] = 'AktuelVitrinApp/0.1 (+https://aktuel-vitrin.pages.dev)';
    if (etag != null && etag.isNotEmpty) request.headers['If-None-Match'] = etag;

    // One deadline for the whole attempt: headers, body and every chunk. A server
    // that sends headers and then goes quiet must not hold the app forever.
    final deadline = config.totalTimeout;
    final stopwatch = Stopwatch()..start();
    final streamed = await _client.send(request).timeout(deadline);
    if (streamed.statusCode == HttpStatus.notModified) {
      await streamed.stream.drain<void>();
      return const RemoteNotModified();
    }
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      await streamed.stream.drain<void>();
      throw CatalogStatusException(streamed.statusCode);
    }
    final declared = streamed.contentLength;
    if (declared != null && declared > config.maxResponseBytes) {
      await streamed.stream.drain<void>();
      throw ResponseTooLargeException(declared);
    }
    final bytes = <int>[];
    await for (final chunk in streamed.stream.timeout(deadline)) {
      bytes.addAll(chunk);
      if (bytes.length > config.maxResponseBytes) {
        throw ResponseTooLargeException(bytes.length);
      }
      if (stopwatch.elapsed > deadline) {
        throw TimeoutException('catalog body exceeded ${deadline.inSeconds}s', deadline);
      }
    }
    final response = http.Response.bytes(bytes, streamed.statusCode, headers: streamed.headers);
    // JSON is UTF-8 by RFC 8259; the site sends no charset, so never trust the
    // header default (latin1) or Turkish characters arrive mangled.
    return RemoteBody(utf8.decode(response.bodyBytes), response.headers['etag']);
  }
}
