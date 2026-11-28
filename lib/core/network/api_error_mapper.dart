import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';

/// Turns a Dio error into an [ApiFailure].
///
/// A 403 or 429 is a rate limit only when `x-ratelimit-remaining` is `0`.
/// The reset time comes from `x-ratelimit-reset` (Unix seconds, UTC).
ApiFailure mapDioException(DioException error) {
  if (_isNetwork(error.type)) {
    return const NetworkFailure();
  }
  if (error.error is FormatException) {
    return const UnknownFailure();
  }

  final response = error.response;
  final status = response?.statusCode;
  if (status == 404) {
    return const NotFoundFailure();
  }
  if (response != null && (status == 403 || status == 429)) {
    final resetAt = _rateLimitReset(response);
    if (resetAt != null) {
      return RateLimitedFailure(resetAt);
    }
  }
  return const UnknownFailure();
}

/// Decodes [body]. Bad JSON becomes [UnknownFailure] instead of a crash.
Object? decodeJsonBody(String body) {
  try {
    return jsonDecode(body);
  } on FormatException {
    throw const UnknownFailure();
  }
}

bool _isNetwork(DioExceptionType type) {
  return type == DioExceptionType.connectionTimeout ||
      type == DioExceptionType.sendTimeout ||
      type == DioExceptionType.receiveTimeout ||
      type == DioExceptionType.connectionError ||
      type == DioExceptionType.badCertificate;
}

DateTime? _rateLimitReset(Response<dynamic> response) {
  final remaining = response.headers.value('x-ratelimit-remaining');
  if (remaining != '0') {
    return null;
  }
  final raw = response.headers.value('x-ratelimit-reset');
  final seconds = raw == null ? null : int.tryParse(raw);
  if (seconds == null) {
    return null;
  }
  return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
}
