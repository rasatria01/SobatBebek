// O-06 (T3-01): a network that answers from the fixtures, for contract tests.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:sobat_bebek/llm/llm_params.dart';

/// The text of an answer in the fixtures: recorded, or marked SYNTHETIC.
String fixture(String name) =>
    File('test/llm_contract/fixtures/$name.json').readAsStringSync();

LlmParams shippedLlmParams() => LlmParams.fromJson(
  jsonDecode(File('assets/params/llm_v1.json').readAsStringSync())
      as Map<String, dynamic>,
);

typedef Reply = Future<ResponseBody> Function();

Reply answer(int status, String body) =>
    () async => ResponseBody.fromString(body, status);

/// Answers the requests with [replies] in order, keeping each request.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.replies);

  final List<Reply> replies;
  final requests = <RequestOptions>[];
  final bodies = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    bodies.add(utf8.decode(bytes));
    return replies.removeAt(0)();
  }

  @override
  void close({bool force = false}) {}
}
