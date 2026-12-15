// O-06 (T3-01): the Gemini REST client, the only code that knows its requests and
// answers. Pure Dart. The key travels in the x-goog-api-key header only: never
// in an address, a log line, an error or the audit log. Redirects are not
// followed, and each request is bounded in time and size. Nothing is retried: a
// retry costs quota. Only another model is tried: down from the stronger one,
// or the shipped one in place of a refused choice (T3-08), within the budget of
// requests if one is set.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../core/logger.dart';
import '../core/result.dart';
import 'llm_params.dart';
import 'llm_provider.dart';
import 'quota_guard.dart';

const _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/';
const _keyHeader = 'x-goog-api-key';

/// A batch of [maxEmbedTexts] vectors is about 2 MB of JSON.
const _maxAnswerBytes = 8 * 1024 * 1024;

const _maxModelPages = 5;

// Visible ASCII, so that a pasted line break can never reach a header error.
final _keyShape = RegExp(r'^[\x21-\x7e]{1,256}$');

const _blockedReasons = {
  'SAFETY',
  'RECITATION',
  'LANGUAGE',
  'BLOCKLIST',
  'PROHIBITED_CONTENT',
  'SPII',
};

/// One answer from the service; [text] is its body when [failure] is null.
typedef _Answer = ({int? status, String? text, LlmFailure? failure});

class GeminiClient implements LlmProvider {
  GeminiClient({
    required this._guard,
    required this._readKey,
    HttpClientAdapter? adapter,
    Logger? logger,
    this.timeout = const Duration(seconds: 60),
    this.fullerTimeout = const Duration(seconds: 20),
    this.maxBytes = _maxAnswerBytes,
    int? maxRequests,
    Set<String>? refused,
  }) : _left = maxRequests,
       _refused = refused ?? {},
       _log = logger ?? Logger(),
       _dio = Dio(
         BaseOptions(
           baseUrl: _baseUrl,
           connectTimeout: const Duration(seconds: 10),
           followRedirects: false,
           maxRedirects: 0,
           responseType: ResponseType.stream,
           validateStatus: (_) => true,
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final QuotaGuard _guard;
  final Future<String?> Function() _readKey;
  final Logger _log;
  final Dio _dio;

  /// For a whole request, from sending to the last byte.
  final Duration timeout;

  /// The same for the stronger model, before the step down from it (T3-08).
  final Duration fullerTimeout;
  final int maxBytes;

  /// Requests that count against a quota still allowed; null: no limit.
  int? _left;

  /// Chosen models the service refused; the shipped one is asked instead.
  final Set<String> _refused;

  LlmParams get _params => _guard.params;

  @override
  Future<Result<List<LlmModel>>> listModels() => _safely('models', () async {
    final (key, noKey) = await _key();
    if (key == null) return Err(noKey!);
    final models = <LlmModel>[];
    String? page;
    for (var i = 0; i < _maxModelPages; i++) {
      final query = {'pageSize': '1000', 'pageToken': ?page};
      final answer = await _send('GET', 'models', key, query: query);
      final parsed = answer.failure == null ? _models(answer.text!) : null;
      final failure =
          answer.failure ??
          (parsed == null ? LlmFailure.invalidResponse : null);
      await _guard.record(payload: _payload('models', answer, failure, query));
      if (failure != null) return _fail('models', failure, answer.status);
      models.addAll(parsed!.$1);
      page = parsed.$2;
      if (page == null) break;
    }
    return Ok(models);
  });

  @override
  Future<Result<LlmReply<Map<String, dynamic>>>> generateJson({
    required String instruction,
    required String input,
    required Map<String, Object?> schema,
    bool fuller = false,
    String? refId,
  }) => _generate(instruction, {'text': input}, schema, fuller, refId);

  @override
  Future<Result<LlmReply<Map<String, dynamic>>>> readImage({
    required String instruction,
    required Uint8List image,
    required String mimeType,
    required Map<String, Object?> schema,
  }) => _generate(
    instruction,
    {
      'inlineData': {'mimeType': mimeType, 'data': base64Encode(image)},
    },
    schema,
    false,
    null,
  );

  /// One JSON answer about [part], the text or the picture of a question.
  Future<Result<LlmReply<Map<String, dynamic>>>> _generate(
    String instruction,
    Map<String, Object?> part,
    Map<String, Object?> schema,
    bool fuller,
    String? refId,
  ) => _safely('generate', () async {
    final (key, noKey) = await _key();
    if (key == null) return Err(noKey!);
    final body = _requestBody(instruction, part, schema);
    Future<Result<LlmReply<Map<String, dynamic>>>> ask(
      String model, [
      Duration? limit,
    ]) => _call(
      'generate',
      model,
      'generateContent',
      body,
      key,
      _generated,
      refId,
      limit: limit,
    );
    Result<LlmReply<Map<String, dynamic>>> result = const Err(LlmFailure.quota);
    final chain = _guard.chain(fuller: fuller);
    for (final (i, chosen) in chain.indexed) {
      final last = i == chain.length - 1;
      final shipped = _guard.shippedFor(chosen);
      var model = shipped != null && _refused.contains(chosen)
          ? shipped
          : chosen;
      final limit = fuller && !last ? fullerTimeout : null;
      var reply = await ask(model, limit);
      // A chosen model the service refuses (400, 404): the shipped one, at once
      // in the last role, else from the next question on.
      if (reply case Err(error: LlmFailure.rejected)
          when shipped != null && model != shipped) {
        _refused.add(chosen);
        if (last && _left != 0) reply = await ask(shipped);
      }
      result = reply;
      if (reply case Err(:final error)) {
        // Out of calls, by the app's count or by a 429: step down.
        if (error == LlmFailure.quota) continue;
        // So does a stronger model that fails or is refused.
        if (!last &&
            _left != 0 &&
            (error == LlmFailure.server ||
                error == LlmFailure.network ||
                error == LlmFailure.rejected)) {
          continue;
        }
      }
      // The last model of a fuller answer is the normal one.
      if (reply case Ok(:final value) when fuller && last) {
        return Ok(LlmReply(value.value, value.model, fellBack: true));
      }
      return result;
    }
    return result;
  });

  @override
  Future<Result<LlmReply<Map<String, dynamic>>>> transcribeAudio({
    required String instruction,
    required Uint8List audio,
    required String mimeType,
    required Map<String, Object?> schema,
    String? refId,
  }) => _safely('transcribe', () async {
    final (key, noKey) = await _key();
    if (key == null) return Err(noKey!);
    final part = {
      'inlineData': {'mimeType': mimeType, 'data': base64Encode(audio)},
    };
    return _lite(
      'transcribe',
      _requestBody(instruction, part, schema),
      key,
      refId,
    );
  });

  @override
  Future<Result<LlmReply<Map<String, dynamic>>>> readPhotos({
    required String instruction,
    required List<Uint8List> images,
    required String mimeType,
    required Map<String, Object?> schema,
    String? refId,
  }) => _safely('photos', () async {
    final (key, noKey) = await _key();
    if (key == null) return Err(noKey!);
    return _lite(
      'photos',
      _requestBody(instruction, [
        for (final image in images)
          {
            'inlineData': {'mimeType': mimeType, 'data': base64Encode(image)},
          },
      ], schema),
      key,
      refId,
    );
  });

  /// One call of the Flash-Lite model, the shipped one in place of a chosen
  /// model the service refuses (as in [_generate]), once more if calls are left.
  Future<Result<LlmReply<Map<String, dynamic>>>> _lite(
    String op,
    Map<String, Object?> body,
    String key,
    String? refId,
  ) async {
    final chosen = _params.flashLiteModel;
    final shipped = _guard.shippedFor(chosen);
    final model = shipped != null && _refused.contains(chosen)
        ? shipped
        : chosen;
    Future<Result<LlmReply<Map<String, dynamic>>>> ask(String m) =>
        _call(op, m, 'generateContent', body, key, _generated, refId);
    var reply = await ask(model);
    if (reply case Err(error: LlmFailure.rejected)
        when shipped != null && model != shipped) {
      _refused.add(chosen);
      if (_left != 0) reply = await ask(shipped);
    }
    return reply;
  }

  @override
  Future<Result<LlmReply<List<List<double>>>>> embed(
    List<String> texts, {
    required EmbedUse use,
    String? title,
    String? refId,
  }) => _safely('embed', () async {
    if (texts.isEmpty || texts.length > maxEmbedTexts) {
      return const Err(LlmFailure.rejected);
    }
    // Under a budget the last request is kept for the answer.
    if (_left case final left? when left < 2) {
      return const Err(LlmFailure.quota);
    }
    final (key, noKey) = await _key();
    if (key == null) return Err(noKey!);
    final model = _params.embeddingModel;
    final template = use == EmbedUse.query
        ? _params.queryTemplate
        : _params.documentTemplate;
    final requests = [
      for (final text in texts)
        {
          'model': 'models/$model',
          'content': {
            'parts': [
              {'text': _fill(template, text, title)},
            ],
          },
          'embedContentConfig': {
            'outputDimensionality': _params.embeddingDimensions,
          },
        },
    ];
    final one = requests.length == 1;
    return _call(
      'embed',
      model,
      one ? 'embedContent' : 'batchEmbedContents',
      one ? requests.single : {'requests': requests},
      key,
      (json) => _embedded(
        json,
        count: texts.length,
        dimensions: _params.embeddingDimensions,
      ),
      refId,
    );
  });

  /// One request that counts against the quota of [model].
  Future<Result<LlmReply<T>>> _call<T>(
    String op,
    String model,
    String method,
    Map<String, Object?> body,
    String key,
    _Parsed<T> Function(Map<String, dynamic> json) parse,
    String? refId, {
    Duration? limit,
  }) async {
    final text = jsonEncode(body);
    if (_left == 0) return const Err(LlmFailure.quota);
    final day = await _guard.reserve(model, request: text, refId: refId);
    if (day == null) return const Err(LlmFailure.quota);
    if (_left case final left?) _left = left - 1;
    final answer = await _send(
      'POST',
      'models/$model:$method',
      key,
      body: text,
      limit: limit,
    );
    var failure = answer.failure;
    final json = failure == null ? _object(answer.text!) : null;
    T? value;
    if (failure == null) {
      if (json == null) {
        failure = LlmFailure.invalidResponse;
      } else {
        (value, failure) = parse(json);
      }
    }
    final (tokensIn, tokensOut) = _tokens(json);
    await _guard.record(
      payload: _payload(op, answer, failure, body),
      model: model,
      day: day,
      tokensIn: tokensIn,
      tokensOut: tokensOut,
      limited: answer.status == 429,
      refId: refId,
    );
    if (failure != null) return _fail('$op $model', failure, answer.status);
    return Ok(LlmReply(value as T, model));
  }

  Future<(String?, LlmFailure?)> _key() async {
    final String? key;
    try {
      key = (await _readKey())?.trim();
    } catch (error) {
      _log.warn('llm key not readable: ${error.runtimeType}');
      return (null, LlmFailure.noKey);
    }
    if (key == null || key.isEmpty) return (null, LlmFailure.noKey);
    _log.addSecret(key);
    if (!_keyShape.hasMatch(key)) return (null, LlmFailure.keyRejected);
    return (key, null);
  }

  Future<_Answer> _send(
    String method,
    String path,
    String key, {
    String? body,
    Map<String, String>? query,
    Duration? limit,
  }) async {
    final cancel = CancelToken();
    Future<_Answer> exchange() async {
      final response = await _dio.request<ResponseBody>(
        path,
        data: body,
        queryParameters: query,
        cancelToken: cancel,
        options: Options(
          method: method,
          contentType: body == null ? null : Headers.jsonContentType,
          headers: {_keyHeader: key},
        ),
      );
      final status = response.statusCode;
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in response.data!.stream) {
        bytes.add(chunk);
        if (bytes.length > maxBytes) {
          return (
            status: status,
            text: null,
            failure: LlmFailure.invalidResponse,
          );
        }
      }
      final text = utf8.decode(bytes.takeBytes(), allowMalformed: true);
      final failure = _statusFailure(status, text);
      return (
        status: status,
        text: failure == null ? text : null,
        failure: failure,
      );
    }

    try {
      return await exchange().timeout(limit ?? timeout);
    } catch (_) {
      // The error is dropped unread: it may quote the request.
      return (status: null, text: null, failure: LlmFailure.network);
    } finally {
      cancel.cancel();
    }
  }

  /// Nothing is thrown past this class, and only the type of a fault is logged.
  Future<Result<T>> _safely<T>(
    String op,
    Future<Result<T>> Function() run,
  ) async {
    try {
      return await run();
    } catch (error) {
      _log.error('llm $op failed: ${error.runtimeType}');
      return const Err(LlmFailure.internal);
    }
  }

  Err<T> _fail<T>(String what, LlmFailure failure, int? status) {
    _log.warn('llm $what: ${failure.name}, status ${status ?? 'none'}');
    return Err(failure);
  }

  /// The text whose SHA-256 the audit entry keeps: what was sent and what came
  /// back. The key is in neither, and the body of an error is not included.
  String _payload(
    String op,
    _Answer answer,
    LlmFailure? failure,
    Object request,
  ) => jsonEncode({
    'op': op,
    'status': answer.status,
    'outcome': failure?.name ?? 'ok',
    'request': request,
    'response': answer.text,
  });
}

Map<String, Object?> _requestBody(
  String instruction,
  Object part, // one part, or a list of them
  Map<String, Object?> schema,
) => {
  'systemInstruction': {
    'parts': [
      {'text': instruction},
    ],
  },
  'contents': [
    {
      'role': 'user',
      'parts': part is List ? part : [part],
    },
  ],
  'generationConfig': {
    'responseFormat': {
      'text': {'mimeType': 'APPLICATION_JSON', 'schema': schema},
    },
  },
};

/// A value, or why the answer holds none.
typedef _Parsed<T> = (T?, LlmFailure?);

LlmFailure? _statusFailure(int? status, String body) => switch (status) {
  200 => null,
  429 => LlmFailure.quota,
  401 || 403 => LlmFailure.keyRejected,
  400 when _isBadKey(body) => LlmFailure.keyRejected,
  408 => LlmFailure.network,
  final int s when s >= 500 => LlmFailure.server,
  _ => LlmFailure.rejected,
};

/// A wrong key can come as 400 INVALID_ARGUMENT with this reason.
bool _isBadKey(String body) {
  if (_object(body) case {'error': {'details': final List<Object?> details}}) {
    return details.any((d) => d is Map && d['reason'] == 'API_KEY_INVALID');
  }
  return false;
}

Map<String, dynamic>? _object(String text) {
  try {
    final json = jsonDecode(text);
    return json is Map<String, dynamic> ? json : null;
  } on FormatException {
    return null;
  }
}

(int?, int?) _tokens(Map<String, dynamic>? json) {
  final usage = json?['usageMetadata'];
  if (usage is! Map) return (null, null);
  // A count from outside the 32-bit range is not believed, so that adding
  // counts cannot overflow.
  int? count(String name) {
    final value = usage[name];
    return value is int && value >= 0 && value < 1 << 31 ? value : null;
  }

  final answer = count('candidatesTokenCount');
  final thoughts = count('thoughtsTokenCount');
  return (
    count('promptTokenCount'),
    answer == null && thoughts == null ? null : (answer ?? 0) + (thoughts ?? 0),
  );
}

_Parsed<Map<String, dynamic>> _generated(Map<String, dynamic> json) {
  if (json case {'promptFeedback': {'blockReason': String _}}) {
    return (null, LlmFailure.blocked);
  }
  if (json case {'candidates': [final Map<String, dynamic> first, ...]}) {
    final reason = first['finishReason'];
    if (_blockedReasons.contains(reason)) return (null, LlmFailure.blocked);
    // Anything but a finished answer, such as MAX_TOKENS, is not used.
    if (reason == 'STOP') {
      if (first case {'content': {'parts': final List<Object?> parts}}) {
        final text = [
          for (final part in parts)
            if (part case {'text': final String t} when part['thought'] != true)
              t,
        ].join();
        final value = _object(text);
        if (value != null) return (value, null);
      }
    }
  }
  return (null, LlmFailure.invalidResponse);
}

/// [count] vectors of [dimensions] numbers, in the order of the texts.
_Parsed<List<List<double>>> _embedded(
  Map<String, dynamic> json, {
  required int count,
  required int dimensions,
}) {
  final found = json.containsKey('embedding')
      ? [json['embedding']]
      : json['embeddings'];
  if (found is List && found.length == count) {
    final vectors = <List<double>>[];
    for (final entry in found) {
      if (entry case {'values': final List<Object?> values}
          when values.length == dimensions &&
              values.every((v) => v is num && v.isFinite)) {
        vectors.add([for (final v in values) (v as num).toDouble()]);
      }
    }
    if (vectors.length == count) return (vectors, null);
  }
  return (null, LlmFailure.invalidResponse);
}

/// One page of the model list and the token of the next one, or null if [text]
/// is not such a page.
(List<LlmModel>, String?)? _models(String text) {
  final json = _object(text);
  final models = json?['models'] ?? const <Object?>[];
  final next = json?['nextPageToken'];
  if (json == null || models is! List || next is! String?) return null;
  return (
    [
      for (final model in models)
        if (model case {'name': final String name}
            // An id the app could not put into an address is left out.
            when name.startsWith('models/') && isModelId(name.substring(7)))
          (
            id: name.substring(7),
            name: switch (model['displayName']) {
              final String shown => shown,
              _ => name.substring(7),
            },
            generates: _supports(model, 'generateContent'),
            embeds: _supports(model, 'embedContent'),
          ),
    ],
    next == '' ? null : next,
  );
}

bool _supports(Map<Object?, Object?> model, String method) =>
    switch (model['supportedGenerationMethods']) {
      final List<Object?> methods => methods.contains(method),
      _ => false,
    };

final _slot = RegExp(r'\{(text|title)\}');

/// [template] with its slots filled in one pass, so a slot name inside a text
/// stays as it is.
String _fill(String template, String text, String? title) => template
    .replaceAllMapped(_slot, (m) => m[1] == 'text' ? text : title ?? 'none');
