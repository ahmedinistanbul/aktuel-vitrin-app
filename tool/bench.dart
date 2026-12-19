// Reproducible measurement for the numbers quoted in docs/ARCHITECTURE.md.
//
//   curl -s https://aktuel-vitrin.pages.dev/data/page.json -o /tmp/page.json
//   dart run tool/bench.dart /tmp/page.json
//
// It parses the real snapshot and times decode + map, index build, a linear
// search and a full field touch. Desktop JIT numbers; multiply by 3-6 for a
// mid-range Android device, which is why the app parses in an isolate.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

import 'package:aktuel_vitrin_app/data/models/snapshot_parser.dart';
import 'package:aktuel_vitrin_app/domain/usecases/search_offers.dart';

void main(List<String> args) {
  final path = args.isEmpty ? '/tmp/page.json' : args.first;
  final raw = File(path).readAsStringSync();
  print('snapshot: $path (${raw.length} bytes)');

  for (var run = 1; run <= 3; run++) {
    final decode = Stopwatch()..start();
    final rows = jsonDecode(raw) as List<dynamic>;
    final decodeMs = decode.elapsedMicroseconds / 1000;

    final parse = Stopwatch()..start();
    final snapshot = parseSnapshot(raw, DateTime.now().toUtc(), fromCache: false);
    final parseMs = parse.elapsedMicroseconds / 1000;

    final search = Stopwatch()..start();
    final hits = SearchOffers.call(
      offers: snapshot.offers,
      searchIndex: snapshot.searchIndex,
      query: 'deterjan',
      limit: 100000,
    );
    final searchMs = search.elapsedMicroseconds / 1000;

    print(
      'run=$run rows=${rows.length} offers=${snapshot.offers.length} '
      'jsonDecode=${decodeMs.toStringAsFixed(1)}ms '
      'parse+index=${parseMs.toStringAsFixed(1)}ms '
      'search=${searchMs.toStringAsFixed(2)}ms hits=${hits.length}',
    );
  }
}
