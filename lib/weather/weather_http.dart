// D-05 (T2-10): the one GET the weather clients make, bounded in time and size.
// No key, no cookie, nothing but the address.
import 'dart:convert';
import 'dart:io';

typedef HttpGet = Future<String> Function(Uri url);

/// The body of [url]. Throws on anything but a 200 answer of at most [maxBytes]
/// within [timeout]. No message names the address: it holds the location.
Future<String> httpGet(
  Uri url, {
  Duration timeout = const Duration(seconds: 15),
  int maxBytes = 512 * 1024,
}) async {
  final client = HttpClient()
    ..connectionTimeout = timeout
    ..userAgent = 'weather-client/1.0';
  try {
    return await _read(client, url, maxBytes).timeout(timeout);
  } finally {
    client.close(force: true);
  }
}

Future<String> _read(HttpClient client, Uri url, int maxBytes) async {
  final request = await client.getUrl(url);
  // The location goes to the named service only.
  request.followRedirects = false;
  final response = await request.close();
  if (response.statusCode != HttpStatus.ok) {
    throw HttpException('status ${response.statusCode}');
  }
  final bytes = <int>[];
  await for (final chunk in response) {
    bytes.addAll(chunk);
    if (bytes.length > maxBytes) throw const HttpException('answer too large');
  }
  return utf8.decode(bytes);
}
