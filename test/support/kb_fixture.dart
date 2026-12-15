// P4 (T3-05): a throwaway repo root holding invented source documents, for the
// knowledge base tests. No source text is copied from anywhere.
import 'dart:convert';
import 'dart:io';

import 'package:sobat_bebek/domain/kb/params.dart';

import '../../tool/check_blocklist.dart';
import '../../tool/kb_builder.dart';

Map<String, dynamic> kbJson() =>
    jsonDecode(File('assets/params/kb_v1.json').readAsStringSync())
        as Map<String, dynamic>;

KbParams kbParams([Map<String, int> changed = const {}]) => KbParams.fromJson({
  ...kbJson(),
  for (final e in changed.entries) e.key: {'v': e.value},
});

/// [n] words that start with [word].
String filler(int n, [String word = 'kata']) =>
    [word, for (var i = 1; i < n; i++) 'kata$i'].join(' ');

String sourceFile(
  String id,
  String body, {
  String title = 'Panduan uji',
  bool cleared = true,
}) =>
    '---\nid: $id\ntitle: $title\npublisher: Penerbit uji\nyear: 2020\n'
    'language: id\nurl: https://example.test/$id\nlicence: uji\n'
    '${cleared ? 'licence_cleared: yes\n' : ''}'
    'note: karangan untuk tes\n---\n$body\n';

/// A temp folder with the shipped parameters and [sources] by file name.
Directory kbRoot(Map<String, String> sources) {
  final root = Directory.systemTemp.createTempSync('kb_root');
  Directory('${root.path}/assets/params').createSync(recursive: true);
  for (final path in [
    'assets/params/kb_v1.json',
    'assets/params/llm_v1.json',
    'assets/params/llm_v2.json',
    blocklistPath,
  ]) {
    File(path).copySync('${root.path}/$path');
  }
  Directory('${root.path}/$sourcesDir').createSync(recursive: true);
  for (final e in sources.entries) {
    File('${root.path}/$sourcesDir/${e.key}').writeAsStringSync(e.value);
  }
  return root;
}
