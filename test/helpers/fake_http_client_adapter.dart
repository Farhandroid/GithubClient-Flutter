import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A Dio adapter that never opens a socket.
class FakeHttpClientAdapter implements HttpClientAdapter {
  new(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

/// JSON response with the content type Dio expects.
ResponseBody jsonBody(
  String body,
  int statusCode, {
  Map<String, List<String>> headers = const {},
}) {
  return ResponseBody.fromString(
    body,
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
      ...headers,
    },
  );
}
