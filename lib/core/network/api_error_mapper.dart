import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';

/// Turns a Dio error into an [ApiFailure].
///
/// A 403 or 429 with `x-ratelimit-remaining: 0` uses `x-ratelimit-reset`.
/// Otherwise a 403 or 429 with `retry-after` in seconds waits that long
/// from [now]. An HTTP-date `retry-after` is not a rate limit.
ApiFailure mapDioException(
  DioException error, {
  DateTime Function() now = DateTime.now,
}) {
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
  // The BFF uses 400 for a bad request and 502 when GitHub or SSM fails.
  if (status == 400 || status == 502) {
    return const UnknownFailure();
  }
  if (response != null && (status == 403 || status == 429)) {
    final resetAt = _primaryReset(response) ?? _secondaryReset(response, now);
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

DateTime? _secondaryReset(Response<dynamic> response, DateTime Function() now) {
  final seconds = int.tryParse(response.headers.value('retry-after') ?? '');
  if (seconds == null || seconds < 0) {
    return null;
  }
  return now().toUtc().add(Duration(seconds: seconds));
}

DateTime? _primaryReset(Response<dynamic> response) {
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
