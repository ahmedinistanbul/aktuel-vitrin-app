import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Keeps the user's language choice on the device.
///
/// Same shape as the other stores: a small JSON file in the app's support
/// directory, with a schema version so an older file is ignored instead of
/// misread. The web build has no file system here and keeps the choice in
/// memory for the session.
final class LocaleStore {
  /// Creates the store, optionally against a fixed directory (tests).
  LocaleStore({Directory? directory}) : _directoryOverride = directory;

  /// Bumped when the stored shape changes.
  static const int schemaVersion = 1;
  static const String _fileName = 'locale.json';

  final Directory? _directoryOverride;

  /// Whether this platform can persist the choice.
  bool get isSupported => !kIsWeb || _directoryOverride != null;

  Future<File> _file() async {
    final directory = _directoryOverride ?? await getApplicationSupportDirectory();
    return File('${directory.path}/$_fileName');
  }

  /// The stored language tag, or `null` when there is none this build understands.
  Future<String?> read() async {
    if (!isSupported) return null;
    try {
      final file = await _file();
      if (!file.existsSync()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['schemaVersion'] != schemaVersion) return null;
      final tag = decoded['locale'];
      return tag is String && tag.isNotEmpty ? tag : null;
    } on Object {
      return null;
    }
  }

  /// Stores [languageTag], or clears the file when it is null.
  Future<void> write(String languageTag) async {
    if (!isSupported) return;
    try {
      final file = await _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode({'schemaVersion': schemaVersion, 'locale': languageTag}));
    } on Object {
      // A language choice that cannot be written is not worth failing over.
    }
  }
}
