import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:github_client_flutter/core/config/api_config.dart';
import 'package:github_client_flutter/core/network/api_error_mapper.dart';
import 'package:github_client_flutter/core/network/github_headers_interceptor.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'github_api.g.dart';

/// Builds the Dio client used for every GitHub request.
///
/// [enableLogging] is true only in debug. Logs omit headers and bodies so a
/// later token cannot land in the console.
Dio createGithubDio(ApiConfig config, {required bool enableLogging}) {
  final baseUrl = config.baseUrl;
  if (!baseUrl.startsWith('https://')) {
    throw StateError('The GitHub API base URL must use HTTPS.');
  }

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
    ),
  );
  dio.interceptors.add(GithubHeadersInterceptor(config));
  if (enableLogging) {
    dio.interceptors.add(
      LogInterceptor(requestHeader: false, responseHeader: false),
    );
  }
  return dio;
}

/// One place that performs GitHub requests and maps their errors.
class GithubApi {
  new(this._dio, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final Dio _dio;
  final DateTime Function() _now;

  /// GET [path]. [path] must already be a safe relative path.
  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<dynamic>(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      throw mapDioException(error, now: _now);
    }
  }
}

@riverpod
Dio dio(Ref ref) {
  final client = createGithubDio(
    ref.watch(apiConfigProvider),
    enableLogging: kDebugMode,
  );
  ref.onDispose(client.close);
  return client;
}

@riverpod
GithubApi githubApi(Ref ref) => GithubApi(ref.watch(dioProvider));
