// O-06 (T3-01): the app's language model, its key read from secure storage and
// from nowhere else (but for one being tested, T3-02). Kept apart from the
// client, which stays pure Dart for the command line tools.
import 'package:dio/dio.dart' show HttpClientAdapter;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'gemini_client.dart';
import 'llm_provider.dart';
import 'quota_guard.dart';

/// Where the key lives in flutter_secure_storage (T3-02 writes it).
const apiKeyName = 'gemini_api_key';

/// [adapter] replaces the network in tests. [key] is a pasted key that is not
/// stored yet, to be tested. [maxRequests] and [refused] as in [GeminiClient].
LlmProvider appLlm(
  QuotaGuard guard, {
  HttpClientAdapter? adapter,
  String? key,
  int? maxRequests,
  Set<String>? refused,
}) => GeminiClient(
  guard: guard,
  adapter: adapter,
  maxRequests: maxRequests,
  refused: refused,
  readKey: () async =>
      key ?? await const FlutterSecureStorage().read(key: apiKeyName),
);
