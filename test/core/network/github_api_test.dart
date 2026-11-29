import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/config/api_config.dart';
import 'package:github_client_flutter/core/network/api_error_mapper.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/github_api.dart';

import '../../helpers/fake_http_client_adapter.dart';

void main() {
  const resetSeconds = 1700000000;
  final resetAt = DateTime.fromMillisecondsSinceEpoch(
    resetSeconds * 1000,
    isUtc: true,
  );

  GithubApi apiWith(
    FakeHttpClientAdapter adapter, {
    bool enableLogging = false,
    DateTime Function()? now,
  }) {
    final dio = createGithubDio(githubApiConfig, enableLogging: enableLogging)
      ..httpClientAdapter = adapter;
    return GithubApi(dio, now: now);
  }

  test('closes the dio client when the provider is disposed', () async {
    final container = ProviderContainer();
    final client = container.read(dioProvider);

    container.dispose();

    await expectLater(client.get<void>('/users'), throwsA(isA<DioException>()));
  });

  test('providers expose the public client', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(apiConfigProvider), githubApiConfig);
    final client = container.read(dioProvider);
    expect(client.options.baseUrl, 'https://api.github.com');
    expect(client.options.headers.containsKey('Authorization'), isFalse);
    expect(container.read(githubApiProvider), isA<GithubApi>());
  });

  test('sends the GitHub headers and no Authorization header', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('[]', 200),
    );
    final dio = createGithubDio(githubApiConfig, enableLogging: false)
      ..httpClientAdapter = adapter;
    await dio.get<dynamic>(
      '/users',
      options: Options(headers: {'Authorization': 'Bearer secret'}),
    );

    final headers = adapter.requests.single.headers;
    expect(headers['Accept'], 'application/vnd.github+json');
    expect(headers['X-GitHub-Api-Version'], '2026-03-10');
    expect(headers.containsKey('Authorization'), isFalse);
    expect(dio.options.baseUrl, 'https://api.github.com');
    expect(dio.options.connectTimeout, const Duration(seconds: 10));
    expect(dio.options.receiveTimeout, const Duration(seconds: 20));

    const bff = ApiConfig(
      baseUrl: 'https://bff.example.com',
      apiVersion: '2026-03-10',
      connectTimeout: Duration(seconds: 10),
      receiveTimeout: Duration(seconds: 20),
      usesBff: true,
    );
    final bffAdapter = FakeHttpClientAdapter(
      (options) async => jsonBody('{}', 200),
    );
    final bffDio = createGithubDio(bff, enableLogging: false)
      ..httpClientAdapter = bffAdapter;
    await bffDio.get<dynamic>(
      '/users',
      options: Options(headers: {'Authorization': 'Bearer secret'}),
    );
    expect(
      bffAdapter.requests.single.headers.containsKey('Authorization'),
      isFalse,
    );
    expect(bffDio.options.baseUrl, 'https://bff.example.com');
  });

  test('refuses a base URL that is not HTTPS', () {
    const http = ApiConfig(
      baseUrl: 'http://api.github.com',
      apiVersion: '2026-03-10',
      connectTimeout: Duration(seconds: 10),
      receiveTimeout: Duration(seconds: 20),
    );
    expect(() => createGithubDio(http, enableLogging: false), throwsStateError);
  });

  test('logs only in debug and never logs headers or bodies', () {
    final quiet = createGithubDio(githubApiConfig, enableLogging: false);
    final verbose = createGithubDio(githubApiConfig, enableLogging: true);

    expect(quiet.interceptors.whereType<LogInterceptor>(), isEmpty);
    final log = verbose.interceptors.whereType<LogInterceptor>().single;
    expect(log.requestHeader, isFalse);
    expect(log.responseHeader, isFalse);
    expect(log.requestBody, isFalse);
    expect(log.responseBody, isFalse);
  });

  test('maps a connection error to a network failure', () {
    for (final type in [
      DioExceptionType.connectionError,
      DioExceptionType.badCertificate,
    ]) {
      final adapter = FakeHttpClientAdapter((options) {
        throw DioException(requestOptions: options, type: type);
      });
      expect(apiWith(adapter).get('/users'), throwsA(isA<NetworkFailure>()));
    }
  });

  test('maps 400 and 502 to unknown', () {
    for (final status in [400, 502]) {
      final adapter = FakeHttpClientAdapter(
        (options) async => jsonBody('{"error":"upstream_failure"}', status),
      );
      expect(apiWith(adapter).get('/users'), throwsA(isA<UnknownFailure>()));
    }
  });

  test('maps 404 to not found', () {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('{"message":"Not Found"}', 404),
    );
    expect(
      apiWith(adapter).get('/users/missing'),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('maps 403 and 429 with a spent limit to rateLimited', () async {
    for (final status in [403, 429]) {
      final adapter = FakeHttpClientAdapter(
        (options) async => jsonBody(
          '{"message":"rate limit"}',
          status,
          headers: {
            'x-ratelimit-remaining': ['0'],
            'x-ratelimit-reset': ['$resetSeconds'],
          },
        ),
      );
      await expectLater(
        apiWith(adapter).get('/users'),
        throwsA(
          isA<RateLimitedFailure>().having(
            (failure) => failure.resetAt,
            'resetAt',
            resetAt,
          ),
        ),
      );
    }
  });

  test('maps a secondary rate limit from retry-after seconds', () async {
    final now = DateTime.utc(2026, 6, 15, 12);
    for (final status in [403, 429]) {
      final adapter = FakeHttpClientAdapter(
        (options) async => jsonBody(
          '{"message":"secondary rate limit"}',
          status,
          headers: {
            'retry-after': ['120'],
            'x-ratelimit-remaining': ['10'],
          },
        ),
      );
      await expectLater(
        apiWith(adapter, now: () => now).get('/users'),
        throwsA(
          isA<RateLimitedFailure>().having(
            (failure) => failure.resetAt,
            'resetAt',
            now.add(const Duration(seconds: 120)),
          ),
        ),
      );
    }
  });

  test('keeps the primary reset time when the limit is spent', () async {
    final now = DateTime.utc(2026, 6, 15, 12);
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody(
        '{"message":"rate limit"}',
        403,
        headers: {
          'retry-after': ['30'],
          'x-ratelimit-remaining': ['0'],
          'x-ratelimit-reset': ['$resetSeconds'],
        },
      ),
    );
    await expectLater(
      apiWith(adapter, now: () => now).get('/users'),
      throwsA(
        isA<RateLimitedFailure>().having(
          (failure) => failure.resetAt,
          'resetAt',
          resetAt,
        ),
      ),
    );
  });

  test('does not treat a 403 with remaining requests as a rate limit', () {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody(
        '{"message":"forbidden"}',
        403,
        headers: {
          'x-ratelimit-remaining': ['10'],
        },
      ),
    );
    expect(apiWith(adapter).get('/users'), throwsA(isA<UnknownFailure>()));
  });

  test('maps a body that is not JSON to unknown', () {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('not-json', 200),
    );
    expect(apiWith(adapter).get('/users'), throwsA(isA<UnknownFailure>()));
    expect(() => decodeJsonBody('{'), throwsA(isA<UnknownFailure>()));
  });
}
