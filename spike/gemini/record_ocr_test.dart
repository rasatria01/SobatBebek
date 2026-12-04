// P-07 recorder: draws an invented page, sends the picture with the app's own
// transcription prompt and schema through lib/llm and saves the answer as a
// contract fixture. Not run by `flutter test` or CI; the guards are those of
// record_test.dart.
//
//   SOBATBEBEK_DEV_GEMINI_KEY  the developer key, sent in the header only
//   SPIKE_LEDGER               a file keeping the call counts across runs
//
//   flutter test spike/gemini/record_ocr_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart' as rx;
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/core/result.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/prompts/ocr_v1.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';

import '../../test/support/record_app.dart';
import 'record_test.dart' show Recorder, blocklist, key, params, say;

const fixture = 'test/llm_contract/fixtures/ocr_v1_page.json';

/// Invented text, the whole content of the picture.
const lines = [
  'Catatan Kandang Karangan',
  'Alas kandang dijaga kering setiap hari.',
  'Sekam diganti pada hari Senin.',
  'Air minum bersih tersedia pagi dan sore.',
];

Future<Uint8List> drawPage() async {
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(360, 180, marginAll: 24),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (final line in lines)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 10),
                child: pw.Text(line, style: const pw.TextStyle(fontSize: 14)),
              ),
          ],
        ),
      ),
    );
  rx.Pdfrx.cacheDirectoryPath ??= Directory.systemTemp.path;
  await rx.pdfrxFlutterInitialize();
  final opened = await rx.PdfDocument.openData(await doc.save());
  try {
    final page = opened.pages.single;
    final rendered = await page.render(
      fullWidth: page.width * 2,
      fullHeight: page.height * 2,
      backgroundColor: 0xffffffff,
    );
    final image = await rendered!.createImage();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    rendered.dispose();
    image.dispose();
    return png!.buffer.asUint8List();
  } finally {
    await opened.dispose();
  }
}

void main() {
  test('P-07 record a transcription', () async {
    final env = Platform.environment;
    if (key.isEmpty || env['SPIKE_LEDGER'] == null) {
      fail('set SOBATBEBEK_DEV_GEMINI_KEY and SPIKE_LEDGER');
    }
    final png = await drawPage();
    if (env['SPIKE_PAGE'] case final path?) File(path).writeAsBytesSync(png);
    final net = Recorder();
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    await newFarm(db, diskParams());
    final client = GeminiClient(
      guard: QuotaGuard(db, params: params, paramVersion: 2),
      readKey: () async => key,
      adapter: net,
      logger: Logger(sink: say),
    );
    final result = await client.readImage(
      instruction: ocrInstruction,
      image: png,
      mimeType: 'image/png',
      schema: ocrSchema,
    );
    if (net.exchanges.isEmpty) fail('nothing was sent');
    final e = net.exchanges.last;
    final text = switch (result) {
      Ok(:final value) => parseTranscription(value.value),
      Err() => null,
    };
    say('status=${e.status} ms=${e.millis} png=${png.length} text=$text');
    if (e.status != 200) fail('status ${e.status}: stopped');
    final body = jsonDecode(e.response) as Map<String, dynamic>;
    for (final c in body['candidates'] as List? ?? const []) {
      for (final part in (c as Map)['content']?['parts'] as List? ?? []) {
        (part as Map).remove('thoughtSignature');
      }
    }
    final saved = const JsonEncoder.withIndent('  ')
        .convert({'page': lines, 'response': body});
    if (saved.contains(key) ||
        blocklist.isBlocked(saved.replaceAll(RegExp(r'\\[nrt"]'), '  '))) {
      fail('not saved');
    }
    File(fixture).writeAsStringSync('$saved\n');
    say('ledger ${jsonEncode(net.ledger())}');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
