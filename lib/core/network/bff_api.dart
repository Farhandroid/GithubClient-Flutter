import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:github_client_flutter/core/config/api_config.dart';
import 'package:github_client_flutter/core/network/api_error_mapper.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bff_api.g.dart';

/// Builds the Dio client used for every BFF request.
///
/// [enableLogging] is true only in debug. Logs omit headers and bodies so a
/// token cannot land in the console.
Dio createBffDio(ApiConfig config, {required bool enableLogging}) {
  requireHttpsOrigin(config.baseUrl);

  final dio = Dio(
    BaseOptions(
      baseUrl: config.baseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
    ),
  );
  dio.interceptors.add(const _StripAuthorizationInterceptor());
  if (enableLogging) {
    dio.interceptors.add(
      LogInterceptor(requestHeader: false, responseHeader: false),
    );
  }
  return dio;
}

/// Drops `Authorization`. The app never sends a token; the BFF holds it.
class _StripAuthorizationInterceptor extends Interceptor {
  const new();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.remove('Authorization');
    handler.next(options);
  }
}

/// One place that performs BFF requests and maps their errors.
class BffApi {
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
  final client = createBffDio(
    ref.watch(apiConfigProvider),
    enableLogging: kDebugMode,
  );
  ref.onDispose(client.close);
  return client;
}

@riverpod
BffApi bffApi(Ref ref) => BffApi(ref.watch(dioProvider));
