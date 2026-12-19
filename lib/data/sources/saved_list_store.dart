import 'dart:convert';
import 'dart:io';

import 'package:aktuel_vitrin_app/domain/entities/saved_item.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Keeps the shopping list on the device, in one small JSON file.
///
/// The list is the user's own data: it never leaves the phone, and it is written
/// through a temporary file so a crash mid-write cannot truncate it.
final class SavedListStore {
  /// Creates the store, optionally against a fixed directory (tests).
  SavedListStore({Directory? directory}) : _directoryOverride = directory;

  /// Bumped when the file layout changes; older files are ignored.
  static const int schemaVersion = 1;
  static const String _fileName = 'saved_list.json';

  final Directory? _directoryOverride;

  /// The store is a mobile feature; the web build keeps its list in memory.
  bool get isSupported => !kIsWeb || _directoryOverride != null;

  Future<File> _file() async {
    final directory = _directoryOverride ?? await getApplicationSupportDirectory();
    return File('${directory.path}/$_fileName');
  }

  /// Reads the saved list; an absent or unreadable file yields an empty list.
  Future<List<SavedItem>> read() async {
    if (!isSupported) return const [];
    try {
      final file = await _file();
      if (!file.existsSync()) return const [];
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return const [];
      if (decoded['schemaVersion'] != schemaVersion) return const [];
      final rows = decoded['items'];
      if (rows is! List) return const [];
      return [for (final row in rows) ?SavedItem.fromJson(row)];
    } on Object {
      // A corrupt list must not stop the app from opening.
      return const [];
    }
  }

  /// Writes the list atomically.
  Future<void> write(List<SavedItem> items) async {
    if (!isSupported) return;
    final file = await _file();
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(
      jsonEncode({
        'schemaVersion': schemaVersion,
        'items': [for (final item in items) item.toJson()],
      }),
      flush: true,
    );
    await temporary.rename(file.path);
  }
}
