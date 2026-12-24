// Fails when the live catalog publishes product images from a host the app does
// not allow, which is how a chain change turns into grey placeholders on a
// phone instead of a red build.
//
// Run: dart run tool/check_image_hosts.dart
// Exits 1 on drift, 0 when every host is covered or the catalog is unreachable
// (a network blip must not fail a build for the wrong reason).
import 'dart:convert';
import 'dart:io';

import 'package:aktuel_vitrin_app/ui/shared/image_hosts.dart';

const String _catalog = 'https://aktuel-vitrin.pages.dev/data/page.json';

Future<void> main() async {
  final client = HttpClient();
  List<dynamic> rows;
  try {
    final request = await client.getUrl(Uri.parse(_catalog));
    final response = await request.close();
    if (response.statusCode != 200) {
      // A guard that exits 0 without looking reports success for not looking.
      // The build stays green on a network blip, but the log says so.
      stdout.writeln(
        '::warning::catalog answered ${response.statusCode}; the allowlist check did not run',
      );
      return;
    }
    rows = jsonDecode(await response.transform(utf8.decoder).join()) as List<dynamic>;
  } on Object catch (error) {
    stdout.writeln('::warning::catalog unreachable ($error); the allowlist check did not run');
    return;
  }

  final hosts = <String>{};
  for (final row in rows) {
    if (row is! Map) continue;
    final image = row['image'];
    if (image is! String || image.isEmpty) continue;
    final host = Uri.tryParse(image)?.host;
    if (host != null && host.isNotEmpty) hosts.add(host);
  }

  final unknown = hosts.where((host) => !ImageHosts.isAllowed('https://$host/x')).toList()..sort();
  stdout.writeln('${rows.length} offers, ${hosts.length} image hosts');

  // The allowlist can only grow unless something says a host is dead. A host
  // that publishes no rows today is safe to remove; this names it every run
  // instead of waiting for someone to audit a list that only gets longer.
  final dead = ImageHosts.allowed.where((host) => !hosts.contains(host)).toList()..sort();
  if (dead.isNotEmpty) {
    stdout.writeln(
      '::warning::allowlisted image hosts with no rows in the catalog (safe to remove): ${dead.join(', ')}',
    );
  }

  if (unknown.isEmpty) {
    stdout.writeln('every host is allowed');
    return;
  }
  stdout.writeln('::error::image hosts missing from ImageHosts.allowed: ${unknown.join(', ')}');
  exitCode = 1;
}
