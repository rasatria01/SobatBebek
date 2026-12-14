// O-06 (T3-09): every request of a live eval goes through here: one host, a hard
// cap, spacing that keeps under the free limit by the minute, never the fuller
// model, and nothing more after a 429 or a refused key. Headers and bodies are
// not read, so the key is never seen here.
import 'dart:typed_data';

import 'package:dio/dio.dart';

const evalHost = 'generativelanguage.googleapis.com';
const evalRequestCap = 150;

/// Ten in any minute: the eleventh of a run of sends is 61 s after the first.
const evalSpacing = Duration(milliseconds: 6100);

class LimitedAdapter implements HttpClientAdapter {
  LimitedAdapter(
    this._inner, {
    required this.fullerModel,
    this.cap = evalRequestCap,
    this.spacing = evalSpacing,
    DateTime Function()? now,
    Future<void> Function(Duration)? wait,
  }) : _now = now ?? DateTime.now,
       _wait = wait ?? Future<void>.delayed;

  /// Null offline: nothing is ever sent.
  final HttpClientAdapter? _inner;
  final String fullerModel;
  final int cap;
  final Duration spacing;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _wait;

  /// Requests sent, and requests kept back by one of the rules.
  int sent = 0;
  int refused = 0;

  /// Why no more is sent; null while requests may go.
  String? stopReason;

  DateTime? _last;

  Never _refuse(RequestOptions options) {
    refused++;
    throw DioException(requestOptions: options, message: 'refused by the eval');
  }

  bool _allowed(Uri uri) =>
      stopReason == null &&
      sent < cap &&
      uri.scheme == 'https' &&
      uri.host == evalHost &&
      uri.pathSegments.isNotEmpty &&
      uri.pathSegments.last.split(':').first != fullerModel;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final inner = _inner;
    if (inner == null || !_allowed(options.uri)) _refuse(options);
    if (_last case final last?) {
      final left = spacing - _now().difference(last);
      if (left > Duration.zero) await _wait(left);
    }
    if (!_allowed(options.uri)) _refuse(options);
    _last = _now();
    sent++;
    final response = await inner.fetch(options, requestStream, cancelFuture);
    if (response.statusCode == 429) stopReason = 'a 429 answer';
    if (response.statusCode == 401 || response.statusCode == 403) {
      stopReason = 'the key was refused';
    }
    return response;
  }

  @override
  void close({bool force = false}) => _inner?.close(force: force);
}
