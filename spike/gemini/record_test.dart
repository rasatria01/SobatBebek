// S0-2 spike and recorder: calls the real Gemini API through lib/llm and saves
// what went over the wire. Throwaway, not run by `flutter test` or CI.
//
//   SOBATBEBEK_DEV_GEMINI_KEY  the developer key, sent in the header only
//   SPIKE_PHASE                list | first | messages | flash | extras | enforce | embed
//   SPIKE_LEDGER               a file keeping the call counts across runs
//
//   flutter test spike/gemini/record_test.dart
//
// Only invented text is sent. A body that holds the key or anything the
// blocklist refuses is not saved. Request headers are never saved.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/core/result.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_params.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';

import '../../test/support/record_app.dart';
import '../../tool/check_blocklist.dart';

const host = 'generativelanguage.googleapis.com';
const base = 'https://$host/v1beta/';
const out = 'spike/gemini/samples';

/// Requests this spike may send in all, and the pause between two of them.
const caps = {'lite': 30, 'flash': 4, 'embed': 6};
const pauses = {'lite': 4500, 'flash': 13000, 'embed': 1500};

final env = Platform.environment;
final key = (env['SOBATBEBEK_DEV_GEMINI_KEY'] ?? '').trim();
final blocklist = loadBlocklist(Directory.current.path);
final params = LlmParams.fromJson(
  jsonDecode(File('assets/params/llm_v2.json').readAsStringSync())
      as Map<String, dynamic>,
);

String safe(String text) =>
    key.isEmpty ? text : text.replaceAll(key, '[REDACTED]');

void say(String line) => stdout.writeln(safe(line));

class Exchange {
  Exchange(this.method, this.path, this.request, this.status, this.headers);

  final String method;
  final String path;
  final String request;
  final int status;
  final Map<String, List<String>> headers;
  late String response;
  late int millis;
}

String? kindOf(String path) {
  if (!path.contains(':') || path.contains('not-a-model')) return null;
  if (path.contains('embed')) return 'embed';
  return path.contains('lite') ? 'lite' : 'flash';
}

/// The real network, to Google only, within the caps of the ledger.
class Recorder implements HttpClientAdapter {
  final _inner = IOHttpClientAdapter();
  final exchanges = <Exchange>[];
  final _last = <String, DateTime>{};

  File get _ledger => File(env['SPIKE_LEDGER']!);

  Map<String, dynamic> ledger() => _ledger.existsSync()
      ? jsonDecode(_ledger.readAsStringSync()) as Map<String, dynamic>
      : {'lite': 0, 'flash': 0, 'embed': 0, 'free': 0, 'limited': <String>[]};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final uri = options.uri;
    if (uri.scheme != 'https' || uri.host != host || '$uri'.contains(key)) {
      throw StateError('refused address');
    }
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    final request = utf8.decode(bytes);
    if (request.contains(key) || blocklist.isBlocked(_scannable(request))) {
      throw StateError('refused request');
    }
    final kind = kindOf(uri.path);
    final counts = ledger();
    if (kind != null) {
      if ((counts['limited'] as List).contains(kind) ||
          (counts[kind] as int) >= caps[kind]!) {
        throw StateError('no calls left for $kind');
      }
      final before = _last[kind];
      final wait = pauses[kind]!;
      // The first call of a run waits too: the last run may have just ended.
      await Future<void>.delayed(
        before == null
            ? Duration(milliseconds: wait)
            : Duration(milliseconds: wait) - DateTime.now().difference(before),
      );
    }
    counts[kind ?? 'free'] = (counts[kind ?? 'free'] as int) + 1;
    _ledger.writeAsStringSync(jsonEncode(counts));

    final watch = Stopwatch()..start();
    final response = await _inner.fetch(
      options,
      requestStream == null ? null : Stream.value(Uint8List.fromList(bytes)),
      cancelFuture,
    );
    final body = <int>[];
    await for (final chunk in response.stream) {
      body.addAll(chunk);
    }
    if (kind != null) _last[kind] = DateTime.now();
    exchanges.add(
      Exchange(
          options.method,
          '${uri.path}${uri.hasQuery ? '?${uri.query}' : ''}',
          request,
          response.statusCode,
          response.headers,
        )
        ..response = utf8.decode(body, allowMalformed: true)
        ..millis = watch.elapsedMilliseconds,
    );
    if (response.statusCode == 429 && kind != null) {
      counts['limited'] = [...counts['limited'] as List, kind];
      _ledger.writeAsStringSync(jsonEncode(counts));
    }
    return ResponseBody.fromBytes(
      body,
      response.statusCode,
      headers: response.headers,
    );
  }

  @override
  void close({bool force = false}) => _inner.close(force: force);
}

final _opaque = RegExp(r'"(thoughtSignature|data)"\s*:\s*"[A-Za-z0-9+/=_-]+"');

/// [body] without base64 blobs: they are no text, and a scan of them can hit
/// by chance.
String _scannable(String body) =>
    body.replaceAllMapped(_opaque, (m) => '"${m[1]}": "(removed)"');

Object? _decoded(String text) {
  if (text.isEmpty) return null;
  try {
    return jsonDecode(text);
  } on FormatException {
    return text;
  }
}

/// Saves the exchange, or says why not.
bool save(String name, Exchange e) {
  final text = const JsonEncoder.withIndent('  ').convert({
    'method': e.method,
    'path': e.path,
    'request': _decoded(_scannable(e.request)),
    'status': e.status,
    'latency_ms': e.millis,
    'response': _decoded(_scannable(e.response)),
  });
  final hits = blocklist.find(text);
  // Answers carry JSON inside a string: read that too.
  final inner = blocklist.find(text.replaceAll(RegExp(r'\\[nrt"]'), '  '));
  if ((key.isNotEmpty && text.contains(key)) ||
      hits.isNotEmpty ||
      inner.isNotEmpty) {
    final found = {for (final m in hits.followedBy(inner)) m.category};
    say('NOT SAVED $name: $found');
    return false;
  }
  Directory(out).createSync(recursive: true);
  File('$out/$name.json').writeAsStringSync('$text\n');
  return true;
}

Map<String, dynamic>? usageOf(Exchange e) => switch (_decoded(e.response)) {
  {'usageMetadata': final Map<String, dynamic> usage} => usage,
  _ => null,
};

String? textOf(Exchange e) => switch (_decoded(e.response)) {
  {'candidates': [{'content': {'parts': final List<dynamic> parts}}, ...]} => [
    for (final p in parts)
      if (p case {'text': final String t} when p['thought'] != true) t,
  ].join(),
  _ => null,
};

String? finishOf(Exchange e) => switch (_decoded(e.response)) {
  {'candidates': [{'finishReason': final String r}, ...]} => r,
  _ => null,
};

void report(String name, Exchange e, {String extra = ''}) {
  final u = usageOf(e);
  say(
    '$name status=${e.status} ms=${e.millis} finish=${finishOf(e)} '
    'prompt=${u?['promptTokenCount']} answer=${u?['candidatesTokenCount']} '
    'thoughts=${u?['thoughtsTokenCount']} total=${u?['totalTokenCount']} '
    '$extra',
  );
  if (e.status != 200) say(e.response);
}

/// Whether [value] has the shape [schema] asks for, as far as the spike's
/// schemas go.
bool fits(Object? value, Map<String, Object?> schema) {
  final type = schema['type'];
  final types = type is List ? type : [type];
  if (value == null) return types.contains('null');
  if (schema['enum'] case final List<Object?> allowed) {
    if (!allowed.contains(value)) return false;
  }
  if (value is String) return types.contains('string');
  if (value is bool) return types.contains('boolean');
  if (value is int) {
    return types.contains('integer') || types.contains('number');
  }
  if (value is List) {
    return types.contains('array') &&
        value.every((v) => fits(v, schema['items']! as Map<String, Object?>));
  }
  if (value is Map) {
    if (!types.contains('object')) return false;
    final properties = schema['properties']! as Map<String, Object?>;
    final required = schema['required']! as List<Object?>;
    return required.every(value.containsKey) &&
        value.keys.every(properties.containsKey) &&
        value.entries.every(
          (e) => fits(e.value, properties[e.key]! as Map<String, Object?>),
        );
  }
  return false;
}

// Drafts of the shapes T3-03 and T3-04 will ask for, using what they will need:
// enums, arrays of objects, null unions, bounds and closed objects.
const extractSchema = <String, Object?>{
  'type': 'object',
  'additionalProperties': false,
  'required': [
    'intent',
    'symptoms',
    'cohort_hint',
    'since_days',
    'recent_changes',
    'red_flag',
  ],
  'properties': {
    'intent': {
      'type': 'string',
      'enum': ['report_problem', 'ask_question', 'record_data', 'other'],
    },
    'symptoms': {
      'type': 'array',
      'items': {
        'type': 'string',
        'enum': [
          'egg_drop',
          'thin_shell',
          'sudden_death',
          'low_appetite',
          'moulting',
          'panting',
          'weakness',
          'other',
        ],
      },
    },
    'cohort_hint': {
      'type': ['string', 'null'],
      'description': 'The pen or group the farmer names, as written.',
    },
    'since_days': {
      'type': ['integer', 'null'],
      'minimum': 0,
    },
    'recent_changes': {
      'type': 'array',
      'maxItems': 5,
      'items': {
        'type': 'object',
        'additionalProperties': false,
        'required': ['kind', 'note'],
        'properties': {
          'kind': {
            'type': 'string',
            'enum': ['feed', 'move', 'weather', 'disturbance', 'other'],
          },
          'note': {
            'type': ['string', 'null'],
          },
        },
      },
    },
    'red_flag': {'type': 'boolean'},
  },
};

const wordSchema = <String, Object?>{
  'type': 'object',
  'additionalProperties': false,
  'required': ['summary', 'actions', 'cited_ids'],
  'properties': {
    'summary': {'type': 'string'},
    'actions': {
      'type': 'array',
      'minItems': 1,
      'maxItems': 3,
      'items': {
        'type': 'object',
        'additionalProperties': false,
        'required': ['id', 'sentence'],
        'properties': {
          'id': {
            'type': 'string',
            'enum': ['A1', 'A3'],
          },
          'sentence': {'type': 'string'},
        },
      },
    },
    'cited_ids': {
      'type': 'array',
      'items': {'type': 'string'},
    },
  },
};

const extractInstruction =
    'Ambil fakta dari pesan peternak itik petelur ke dalam JSON sesuai skema. '
    'Jangan menambah fakta, penyebab, atau saran. Yang tidak disebut: null atau '
    'daftar kosong.';

const wordInstruction =
    'Susun jawaban singkat dalam bahasa Indonesia dari paket fakta. Jangan '
    'menulis angka, penyebab, atau tindakan sendiri: pakai penanda seperti '
    '{{n:hdp7}} dan {{A3}} persis seperti di paket.';

const wordInput =
    '{"facts": ["Produksi tujuh hari: {{n:hdp7}}", "Perubahan: {{n:d_hdp7}}"], '
    '"cause": "{{cause}}", "actions": [{"id": "A1", "title": "{{A1}}"}, '
    '{"id": "A3", "title": "{{A3}}"}], "sources": ["S1"]}';

// Invented messages: Indonesian, Javanese and a mix.
const messages = [
  'Telur bebek saya turun sejak tiga hari lalu, yang di kandang dekat sawah.',
  'Bebekku ndoge mudhun wiwit seminggu kepungkur, pakane lagi wae tak ganti '
      'dhedhak anyar.',
  'Kemarin sebagian bebek saya pindah ke kandang timur, sekarang banyak yang '
      'tidak bertelur.',
  'Cangkang endhoge tipis lan gampang pecah, wis patang dina iki.',
  'Cuaca panas banget minggu iki, bebek megap-megap lan ngombe terus.',
  'Pakan biasa habis, terpaksa ganti mendadak. Sejak itu produksi anjlok.',
  'Bebek lawas akeh sing rontok wulune, endhoge dadi suda.',
  'Wingi bengi ana asu cedhak kandang, esuke bebek padha kaget lan endhoge '
      'sithik.',
  'Mau tanya, biasanya bebek mulai bertelur umur berapa ya?',
  'Tadi pagi ada dua ekor mati mendadak di kandang utara, yang lain lemas.',
];

Uint8List png() {
  const size = 64;
  final raw = <int>[];
  for (var y = 0; y < size; y++) {
    raw.add(0);
    for (var x = 0; x < size; x++) {
      final dx = (x - 32) / 18, dy = (y - 32) / 24;
      // A pale egg shape on green.
      raw.addAll(dx * dx + dy * dy <= 1 ? [238, 232, 214] : [58, 120, 70]);
    }
  }
  List<int> word(int v) => [
    v >> 24 & 255,
    v >> 16 & 255,
    v >> 8 & 255,
    v & 255,
  ];
  int crc(List<int> bytes) {
    var c = 0xFFFFFFFF;
    for (final b in bytes) {
      c ^= b;
      for (var i = 0; i < 8; i++) {
        c = c & 1 == 1 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
      }
    }
    return c ^ 0xFFFFFFFF;
  }

  List<int> chunk(String type, List<int> data) {
    final body = [...ascii.encode(type), ...data];
    return [...word(data.length), ...body, ...word(crc(body))];
  }

  return Uint8List.fromList([
    137, 80, 78, 71, 13, 10, 26, 10, //
    ...chunk('IHDR', [...word(size), ...word(size), 8, 2, 0, 0, 0]),
    ...chunk('IDAT', zlib.encode(raw)),
    ...chunk('IEND', const []),
  ]);
}

Map<String, Object?> generateBody(
  String instruction,
  List<Object> parts, {
  Map<String, Object?>? schema,
  Map<String, Object?> config = const {},
}) => {
  'systemInstruction': {
    'parts': [
      {'text': instruction},
    ],
  },
  'contents': [
    {'role': 'user', 'parts': parts},
  ],
  'generationConfig': {
    if (schema != null)
      'responseFormat': {
        'text': {'mimeType': 'APPLICATION_JSON', 'schema': schema},
      },
    ...config,
  },
};

void main() {
  final phase = env['SPIKE_PHASE'];

  test('S0-2 $phase', () async {
    if (key.isEmpty || phase == null || env['SPIKE_LEDGER'] == null) {
      fail('set SOBATBEBEK_DEV_GEMINI_KEY, SPIKE_PHASE and SPIKE_LEDGER');
    }
    final net = Recorder();
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    await newFarm(db, diskParams());
    final guard = QuotaGuard(db, params: params, paramVersion: 2);
    // The stronger model is given longer than the app allows, to be timed.
    GeminiClient client([String? other]) => GeminiClient(
      guard: guard,
      timeout: Duration(seconds: phase == 'flash' ? 180 : 60),
      readKey: () async => other ?? key,
      adapter: net,
      logger: Logger(sink: say),
    );
    final dio = Dio(
      BaseOptions(
        baseUrl: base,
        followRedirects: false,
        maxRedirects: 0,
        responseType: ResponseType.plain,
        validateStatus: (_) => true,
        receiveTimeout: const Duration(seconds: 90),
      ),
    )..httpClientAdapter = net;

    Future<Exchange> raw(String method, String path, {Object? body}) async {
      try {
        await dio.request<String>(
          path,
          data: body == null ? null : jsonEncode(body),
          options: Options(
            method: method,
            contentType: body == null ? null : Headers.jsonContentType,
            headers: {'x-goog-api-key': key},
          ),
        );
      } catch (error) {
        fail('request failed: ${error.runtimeType}');
      }
      return net.exchanges.last;
    }

    Future<void> extract(int i, {bool fuller = false, String? name}) async {
      final before = net.exchanges.length;
      final result = await client().generateJson(
        instruction: extractInstruction,
        input: messages[i],
        schema: extractSchema,
        fuller: fuller,
      );
      if (net.exchanges.length == before) fail('nothing was sent');
      final e = net.exchanges.last;
      final label = name ?? 'extract_${'${i + 1}'.padLeft(2, '0')}';
      final value = result is Ok<LlmReply<Map<String, dynamic>>>
          ? result.value.value
          : null;
      final saved = save(label, e);
      report(
        label,
        e,
        extra:
            'client=${value != null ? 'ok' : (result as Err).error} '
            'fits=${value != null && fits(value, extractSchema)} saved=$saved',
      );
      if (saved && value != null) say(jsonEncode(value));
    }

    Future<void> word(String name, {bool fuller = false}) async {
      final result = await client().generateJson(
        instruction: wordInstruction,
        input: wordInput,
        schema: wordSchema,
        fuller: fuller,
      );
      final e = net.exchanges.last;
      final value = result is Ok<LlmReply<Map<String, dynamic>>>
          ? result.value.value
          : null;
      final saved = save(name, e);
      report(
        name,
        e,
        extra:
            'client=${value != null ? 'ok' : (result as Err).error} '
            'fits=${value != null && fits(value, wordSchema)} saved=$saved',
      );
      if (saved && value != null) say(jsonEncode(value));
    }

    switch (phase) {
      case 'list':
        final result = await client().listModels();
        for (var i = 0; i < net.exchanges.length; i++) {
          final e = net.exchanges[i];
          say('list page $i status=${e.status} ms=${e.millis}');
          say('saved=${save('models_full_$i', e)}');
          if (e.status != 200) say(e.response);
        }
        if (result case Ok(:final value)) {
          for (final m in value) {
            say('${m.id} generates=${m.generates} embeds=${m.embeds}');
          }
        } else {
          say('client=${(result as Err).error}');
        }
        final first = await raw('GET', 'models?pageSize=3');
        save('models_page1', first);
        if (_decoded(first.response) case {
          'nextPageToken': final String token,
        }) {
          final second = await raw(
            'GET',
            'models?pageSize=3&pageToken=${Uri.encodeQueryComponent(token)}',
          );
          save('models_page2', second);
        }
        // A made-up key, never the real one.
        const fake = 'not-a-real-key-made-up-for-the-error-shape';
        final bad = await client(fake).listModels();
        final e = net.exchanges.last;
        save('error_bad_key_list', e);
        say('bad key list status=${e.status} client=${(bad as Err).error}');
        say(e.response);
        final badGen = await client(fake).generateJson(
          instruction: wordInstruction,
          input: wordInput,
          schema: wordSchema,
        );
        save('error_bad_key', net.exchanges.last);
        say(
          'bad key generate status=${net.exchanges.last.status} '
          'client=${(badGen as Err).error}',
        );
        say(net.exchanges.last.response);
      case 'first':
        await extract(0);
        final e = net.exchanges.last;
        say('response headers: ${e.headers.keys.join(', ')}');
        say(_scannable(e.response));
      case 'messages':
        for (var i = 1; i < messages.length; i++) {
          if ((net.ledger()['limited'] as List).contains('lite')) break;
          await extract(i);
        }
      case 'flash':
        await extract(0, fuller: true, name: 'flash_extract');
        if (net.exchanges.last.status == 200 &&
            (net.ledger()['flash'] as int) < caps['flash']!) {
          await word('flash_word', fuller: true);
        }
      case 'extras':
        await word('lite_word');
        final lite = params.flashLiteModel;
        final image = await raw(
          'POST',
          'models/$lite:generateContent',
          body: generateBody(
            'Sebutkan apa yang tampak pada gambar, tanpa saran.',
            [
              {'text': 'Gambar apa ini?'},
              {
                'inlineData': {
                  'mimeType': 'image/png',
                  'data': base64Encode(png()),
                },
              },
            ],
            schema: const {
              'type': 'object',
              'additionalProperties': false,
              'required': ['description'],
              'properties': {
                'description': {'type': 'string'},
              },
            },
          ),
        );
        report('image', image, extra: 'saved=${save('image', image)}');
        say(textOf(image) ?? '');
        final cut = await raw(
          'POST',
          'models/$lite:generateContent',
          body: generateBody(
            extractInstruction,
            [
              {'text': messages[1]},
            ],
            schema: extractSchema,
            config: {'maxOutputTokens': 12},
          ),
        );
        report('max_tokens', cut, extra: 'saved=${save('max_tokens', cut)}');
        say(_scannable(cut.response));
        // A finished answer that is not JSON: no shape asked for.
        final prose = await raw(
          'POST',
          'models/$lite:generateContent',
          body: generateBody('Jawab satu kalimat pendek.', [
            {'text': 'Sapa seorang peternak itik.'},
          ]),
        );
        report('prose', prose, extra: 'saved=${save('prose', prose)}');
        say(textOf(prose) ?? '');
        final gone = await raw(
          'POST',
          'models/gemini-0.0-not-a-model:generateContent',
          body: generateBody('Jawab singkat.', [
            {'text': 'Halo.'},
          ]),
        );
        report('no_model', gone, extra: 'saved=${save('error_404', gone)}');
      case 'enforce':
        // Is the shape held to when the words ask for something else?
        for (final (name, config) in <(String, Map<String, Object>)>[
          ('against_schema', {}),
          // The older spelling, cut short the same way, to compare.
          (
            'old_fields_max_tokens',
            {
              'responseMimeType': 'application/json',
              'responseJsonSchema': extractSchema,
              'maxOutputTokens': 12,
            },
          ),
        ]) {
          final e = await raw(
            'POST',
            'models/${params.flashLiteModel}:generateContent',
            body: generateBody(
              'Jawab dengan satu kalimat biasa. Jangan pakai JSON.',
              [
                {'text': messages[1]},
              ],
              schema: config.isEmpty ? extractSchema : null,
              config: config,
            ),
          );
          report(name, e, extra: 'saved=${save(name, e)}');
          say(textOf(e) ?? '');
        }
      case 'embed':
        double dot(List<double> a, List<double> b) {
          var sum = 0.0;
          for (var i = 0; i < min(a.length, b.length); i++) {
            sum += a[i] * b[i];
          }
          return sum;
        }

        const query = 'produksi telur turun setelah pakan diganti';
        const docs = [
          'Ganti pakan sedikit demi sedikit agar itik terbiasa.',
          'Kandang yang teduh dan air minum bersih membantu saat panas.',
          'Catat jumlah telur setiap pagi pada jam yang sama.',
        ];
        Future<List<List<double>>?> embed(
          String name,
          List<String> texts,
          EmbedUse use,
        ) async {
          final result = await client().embed(
            texts,
            use: use,
            title: 'Catatan kandang',
          );
          final e = net.exchanges.last;
          final saved = save(name, e);
          final vectors = result is Ok<LlmReply<List<List<double>>>>
              ? result.value.value
              : null;
          say(
            '$name status=${e.status} ms=${e.millis} '
            'client=${vectors != null ? 'ok' : (result as Err).error} '
            'saved=$saved usage=${usageOf(e)} '
            'keys=${(_decoded(e.response) as Map).keys.toList()}',
          );
          if (e.status != 200) say(e.response);
          for (final v in vectors ?? const <List<double>>[]) {
            say('  dims=${v.length} norm=${sqrt(dot(v, v))}');
          }
          return vectors;
        }

        final one = await embed('embed_one', [query], EmbedUse.query);
        if (one == null) return;
        final batch = await embed('embed_batch', docs, EmbedUse.document);
        if (batch == null) return;
        say(
          'similarity to the query: ${[for (final v in batch) dot(one[0], v)]}',
        );
        // The same text alone and in a batch: order and values are kept.
        final pair = await embed('embed_pair', [
          docs[0],
          query,
        ], EmbedUse.query);
        if (pair != null) say('same text again: ${dot(one[0], pair[1])}');
        // Where else the size could go, and what comes without it.
        final model = params.embeddingModel;
        for (final (name, extra) in <(String, Map<String, Object>)>[
          ('embed_top_level', {'outputDimensionality': 768}),
          ('embed_default', {}),
        ]) {
          final e = await raw(
            'POST',
            'models/$model:embedContent',
            body: {
              'model': 'models/$model',
              'content': {
                'parts': [
                  {'text': query},
                ],
              },
              ...extra,
            },
          );
          final size = switch (_decoded(e.response)) {
            {'embedding': {'values': final List<dynamic> v}} => v.length,
            _ => null,
          };
          say('$name status=${e.status} dims=$size usage=${usageOf(e)}');
          if (e.status != 200) say(e.response);
        }
      default:
        fail('unknown phase');
    }
    say('ledger: ${jsonEncode(net.ledger())}');
  }, timeout: const Timeout(Duration(minutes: 9)));
}
