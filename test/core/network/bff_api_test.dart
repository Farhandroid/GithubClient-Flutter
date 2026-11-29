import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/config/api_config.dart';
import 'package:github_client_flutter/core/network/api_error_mapper.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/bff_api.dart';

import '../../helpers/fake_http_client_adapter.dart';

void main() {
  const resetSeconds = 1700000000;
  final resetAt = DateTime.fromMillisecondsSinceEpoch(
    resetSeconds * 1000,
    isUtc: true,
  );

  BffApi apiWith(
    FakeHttpClientAdapter adapter, {
    bool enableLogging = false,
    DateTime Function()? now,
  }) {
    final dio = createBffDio(bffApiConfig, enableLogging: enableLogging)
      ..httpClientAdapter = adapter;
    return BffApi(dio, now: now);
  }

  test('closes the dio client when the provider is disposed', () async {
    final container = ProviderContainer();
    final client = container.read(dioProvider);

    container.dispose();

    await expectLater(client.get<void>('/users'), throwsA(isA<DioException>()));
  });

  test('providers expose the BFF client and the committed URL', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(apiConfigProvider), bffApiConfig);
    final client = container.read(dioProvider);
    expect(client.options.baseUrl, bffBaseUrl);
    expect(client.options.baseUrl, startsWith('https://'));
    expect(client.options.headers.containsKey('Authorization'), isFalse);
    expect(container.read(bffApiProvider), isA<BffApi>());
  });

  test(
    'sends no Authorization, Accept, or GitHub API version header',
    () async {
      final adapter = FakeHttpClientAdapter(
        (options) async => jsonBody('[]', 200),
      );
      final dio = createBffDio(bffApiConfig, enableLogging: false)
        ..httpClientAdapter = adapter;
      await dio.get<dynamic>(
        '/users',
        options: Options(headers: {'Authorization': 'Bearer secret'}),
      );

      final headers = adapter.requests.single.headers;
      expect(headers.containsKey('Authorization'), isFalse);
      expect(headers.containsKey('Accept'), isFalse);
      expect(headers.containsKey('X-GitHub-Api-Version'), isFalse);
      expect(dio.options.baseUrl, bffBaseUrl);
      expect(dio.options.connectTimeout, const Duration(seconds: 10));
      expect(dio.options.receiveTimeout, const Duration(seconds: 20));
    },
  );

  test('refuses a base URL that is not an https origin', () {
    for (final url in [
      'http://bff.example.com',
      'https://bff.example.com/stage',
      'https://bff.example.com?x=1',
      'https://bff.example.com#frag',
    ]) {
      final config = ApiConfig(
        baseUrl: url,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
      );
      expect(
        () => createBffDio(config, enableLogging: false),
        throwsStateError,
      );
    }
  });

  test('logs only in debug and never logs headers or bodies', () {
    final quiet = createBffDio(bffApiConfig, enableLogging: false);
    final verbose = createBffDio(bffApiConfig, enableLogging: true);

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
      (options) async => jsonBody('{"error":"not_found"}', 404),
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
          '{"error":"rate_limited"}',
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
          '{"error":"rate_limited"}',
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
        '{"error":"rate_limited"}',
        429,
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
        '{"error":"upstream_failure"}',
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
