// R4 safety: CI scan of assets/, lib/ and eval/ for blocked wording (hard rule 3).
// Run from the repo root: dart run tool/check_blocklist.dart

import 'dart:convert';
import 'dart:io';

import 'package:sobat_bebek/domain/safety/blocklist.dart';

const blocklistPath = 'assets/params/blocklist_v2.json';
const scannedDirs = ['assets', 'lib', 'eval'];

/// Exact snippets that may name a blocked word, by file: the vaccination event
/// type, which is a log entry and never advice, and a programming term.
/// Add the narrowest snippet possible; never a bare word or a whole file.
const allowedSnippets = {
  // The label of the log-only event type, in the ARB and its generated code.
  'lib/l10n/app_id.arb': ['"eventVaccination": "Vaksinasi (hanya dicatat)"'],
  'lib/l10n/app_localizations.dart': ["**'Vaksinasi (hanya dicatat)'**"],
  'lib/l10n/app_localizations_id.dart': [
    "String get eventVaccination => 'Vaksinasi (hanya dicatat)';",
  ],
  'lib/core/clock.dart': ['Injectable time source'],
  'lib/domain/record_types.dart': [
    "vaccination('vaccination'), // a log entry only",
  ],
};

/// Code references allowed in any Dart file.
const allowedInDart = ['EventType.vaccination'];

// Not text. The KB builder (T3-05) scans document text before it is packed.
const _binary = {
  'png', 'jpg', 'jpeg', 'webp', 'gif', 'ico', 'ttf', 'otf', 'woff', 'woff2', //
  'sqlite', 'db', 'pdf', 'zip', 'gz', 'mp3', 'ogg', 'wav', 'mp4',
};

Blocklist loadBlocklist(String root) => Blocklist.fromJson(
  jsonDecode(File('$root/$blocklistPath').readAsStringSync())
      as Map<String, dynamic>,
);

final _actionsFile = RegExp(r'^assets/params/actions_v\d+\.json$');

/// One "path:line: category "text"" entry per hit under [root].
List<String> scanTree(String root, Blocklist blocklist) {
  final hits = <String>[];
  for (final dir in scannedDirs) {
    // Throws if a folder is missing, so a wrong root cannot pass silently.
    final files =
        Directory('$root/$dir')
            .listSync(recursive: true)
            .whereType<File>()
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      final path = file.path.substring(root.length + 1).replaceAll(r'\', '/');
      if (path == blocklistPath) continue;
      // File names count too.
      for (final m in blocklist.find(path)) {
        hits.add('$path: ${m.category} "${m.text}" in the file name');
      }
      if (_binary.contains(path.split('.').last.toLowerCase())) continue;
      var text = utf8.decode(file.readAsBytesSync(), allowMalformed: true);
      for (final snippet in [
        ...?allowedSnippets[path],
        if (path.endsWith('.dart')) ...allowedInDart,
      ]) {
        text = text.replaceAll(snippet, ' ' * snippet.length);
      }
      // A written "\n" in a string literal must not glue onto the next word.
      text = text.replaceAll(RegExp(r'\\[nrt]'), '  ');
      // Action templates are also read as they will be shown, filled in.
      final readings = [
        text,
        if (_actionsFile.hasMatch(path)) Blocklist.fillPlaceholders(text),
      ];
      hits.addAll({
        for (final reading in readings)
          for (final m in blocklist.find(reading))
            '$path:${'\n'.allMatches(reading.substring(0, m.start)).length + 1}: '
                '${m.category} "${m.text}"',
      });
    }
  }
  return hits;
}

void main() {
  final root = Directory.current.path;
  final hits = scanTree(root, loadBlocklist(root));
  if (hits.isEmpty) {
    stdout.writeln('Blocklist check passed: ${scannedDirs.join(', ')}.');
    return;
  }
  stderr.writeln('Blocklist check failed (hard rule 3):');
  hits.forEach(stderr.writeln);
  exitCode = 1;
}
