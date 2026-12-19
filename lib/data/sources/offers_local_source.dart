import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// The catalog text and metadata kept on disk between launches.
final class CachedSnapshot {
  /// Creates a cached snapshot record.
  const CachedSnapshot({
    required this.raw,
    required this.etag,
    required this.fetchedAt,
    this.count,
  });

  /// The raw JSON text.
  final String raw;

  /// The ETag the text was received with.
  final String? etag;

  /// When the text was downloaded.
  final DateTime fetchedAt;

  /// How many offers the cached text held, used as the sanity-gate baseline.
  final int? count;
}

/// Stores the catalog in the app's support directory with atomic writes.
final class OffersLocalSource {
  /// Creates the source.
  OffersLocalSource({Directory? directory}) : _directoryOverride = directory;

  /// Bumped whenever the cache layout changes; older caches are discarded.
  static const int schemaVersion = 1;
  static const String _bodyFile = 'snapshot.json';
  static const String _metaFile = 'snapshot.meta.json';

  final Directory? _directoryOverride;

  Future<Directory> _directory() async =>
      _directoryOverride ?? await getApplicationSupportDirectory();

  /// The catalog cache is a mobile feature: the web build has no app support
  /// directory, so it reads the network directly instead of failing to start.
  bool get isSupported => !kIsWeb || _directoryOverride != null;

  /// Reads the cached catalog, returning `null` when absent or unreadable.
  Future<CachedSnapshot?> read() async {
    if (!isSupported) return null;
    try {
      final directory = await _directory();
      final bodyFile = File('${directory.path}/$_bodyFile');
      final metaFile = File('${directory.path}/$_metaFile');
      if (!bodyFile.existsSync() || !metaFile.existsSync()) return null;
      final meta = jsonDecode(await metaFile.readAsString());
      if (meta is! Map<String, dynamic> || meta['schemaVersion'] != schemaVersion) return null;
      final fetchedAt = DateTime.tryParse(meta['fetchedAt'] as String? ?? '');
      if (fetchedAt == null) return null;
      return CachedSnapshot(
        raw: await bodyFile.readAsString(),
        etag: meta['etag'] as String?,
        fetchedAt: fetchedAt,
        count: (meta['count'] as num?)?.toInt(),
      );
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    }
  }

  /// Writes the catalog and its metadata atomically (temp file, then rename).
  Future<void> write(CachedSnapshot snapshot) async {
    if (!isSupported) return;
    final directory = await _directory();
    await directory.create(recursive: true);
    final bodyFile = File('${directory.path}/$_bodyFile');
    final metaFile = File('${directory.path}/$_metaFile');
    await _atomicWrite(bodyFile, snapshot.raw);
    await _atomicWrite(
      metaFile,
      jsonEncode({
        'schemaVersion': schemaVersion,
        'etag': snapshot.etag,
        'fetchedAt': snapshot.fetchedAt.toIso8601String(),
        'count': snapshot.count,
      }),
    );
  }

  /// Deletes the cached catalog.
  Future<void> clear() async {
    final directory = await _directory();
    for (final name in [_bodyFile, _metaFile]) {
      final file = File('${directory.path}/$name');
      if (file.existsSync()) await file.delete();
    }
  }

  Future<void> _atomicWrite(File target, String contents) async {
    final temp = File('${target.path}.tmp');
    await temp.writeAsString(contents, flush: true);
    await temp.rename(target.path);
  }
}
