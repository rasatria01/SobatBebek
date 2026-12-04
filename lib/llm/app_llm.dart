// O-06 (T3-01): the app's language model, its key read from secure storage and
// from nowhere else. Kept apart from the client, which stays pure Dart for the
// command line tools.
import 'package:dio/dio.dart' show HttpClientAdapter;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'gemini_client.dart';
import 'llm_provider.dart';
import 'quota_guard.dart';

/// Where the key lives in flutter_secure_storage (T3-02 writes it).
const apiKeyName = 'gemini_api_key';

/// [adapter] replaces the network in tests.
LlmProvider appLlm(QuotaGuard guard, {HttpClientAdapter? adapter}) =>
    GeminiClient(
      guard: guard,
      adapter: adapter,
      readKey: () => const FlutterSecureStorage().read(key: apiKeyName),
    );
