import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/config/api_config.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/bff_api.dart';
import 'package:github_client_flutter/features/users/data/bff_user_repository.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';

import '../../../helpers/fake_http_client_adapter.dart';

void main() {
  const resetSeconds = 1700000000;

  BffUserRepository repositoryFor(FakeHttpClientAdapter adapter) {
    final dio = createBffDio(bffApiConfig, enableLogging: false)
      ..httpClientAdapter = adapter;
    return BffUserRepository(BffApi(dio));
  }

  test(
    'reads users and next_since and sends no Authorization header',
    () async {
      final adapter = FakeHttpClientAdapter((options) async {
        return jsonBody('''
{
  "users": [
    {"id": 1, "login": "octocat", "avatar_url": "https://example.com/a", "extra": true}
  ],
  "next_since": 9
}
''', 200);
      });
      final dio = createBffDio(bffApiConfig, enableLogging: false)
        ..httpClientAdapter = adapter;
      await dio.get<dynamic>(
        '/users',
        queryParameters: const {'since': 4},
        options: Options(headers: {'Authorization': 'Bearer secret'}),
      );

      final page = await BffUserRepository(BffApi(dio)).getUsers(since: 4);

      expect(adapter.requests.last.path, '/users');
      expect(adapter.requests.last.queryParameters, {'since': 4});
      expect(
        adapter.requests.last.headers.containsKey('Authorization'),
        isFalse,
      );
      expect(page.nextSince, 9);
      expect(page.users.single.login, 'octocat');
    },
  );

  test('rejects a body without the users list', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('[]', 200),
    );
    await expectLater(
      repositoryFor(adapter).getUsers(since: null),
      throwsA(isA<UnknownFailure>()),
    );
  });

  test('maps 400 and 502 to unknown and 429 to the rate limit', () async {
    final badRequest = FakeHttpClientAdapter(
      (options) async => jsonBody('{"error":"invalid_request"}', 400),
    );
    await expectLater(
      repositoryFor(badRequest).getUsers(since: null),
      throwsA(isA<UnknownFailure>()),
    );

    final upstream = FakeHttpClientAdapter(
      (options) async => jsonBody('{"error":"upstream_failure"}', 502),
    );
    await expectLater(
      repositoryFor(upstream).getUsers(since: null),
      throwsA(isA<UnknownFailure>()),
    );

    final limited = FakeHttpClientAdapter(
      (options) async => jsonBody(
        '{"error":"rate_limited"}',
        429,
        headers: {
          'x-ratelimit-remaining': ['0'],
          'x-ratelimit-reset': ['$resetSeconds'],
        },
      ),
    );
    await expectLater(
      repositoryFor(limited).getUsers(since: null),
      throwsA(isA<RateLimitedFailure>()),
    );
  });

  test('the provider builds the BFF repository', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(userRepositoryProvider), isA<BffUserRepository>());
  });
}
