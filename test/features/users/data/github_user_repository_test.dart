import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/config/api_config.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/github_api.dart';
import 'package:github_client_flutter/features/users/data/bff_user_repository.dart';
import 'package:github_client_flutter/features/users/data/github_user_repository.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';

import '../../../helpers/fake_http_client_adapter.dart';

void main() {
  const resetSeconds = 1700000000;

  GithubUserRepository repositoryFor(FakeHttpClientAdapter adapter) {
    final dio = createGithubDio(githubApiConfig, enableLogging: false)
      ..httpClientAdapter = adapter;
    return GithubUserRepository(GithubApi(dio));
  }

  test('maps the first page and skips unusable objects', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('''
[
  {"id": 1, "login": "mojombo", "avatar_url": "https://example.com/1"},
  {"id": "bad", "login": "nope", "avatar_url": "https://example.com/2"},
  "not-an-object",
  {"login": "missing", "avatar_url": "https://example.com/3"}
]
''', 200),
    );

    final page = await repositoryFor(adapter).getUsers(since: null);

    expect(adapter.requests.single.path, '/users');
    expect(adapter.requests.single.queryParameters, isEmpty);
    expect(page.nextSince, isNull);
    expect(page.users, hasLength(1));
    expect(page.users.single.login, 'mojombo');
    expect(page.users.single.avatarUrl, 'https://example.com/1');
  });

  test('follows the next link since cursor', () async {
    final adapter = FakeHttpClientAdapter((options) async {
      final since = options.queryParameters['since'];
      final id = since == null ? 1 : 46;
      return jsonBody(
        '''
[{"id": $id, "login": "user-$id", "avatar_url": "https://example.com/$id"}]
''',
        200,
        headers: {
          if (since == null)
            'link': ['<https://api.github.com/users?since=46>; rel="next"'],
        },
      );
    });

    final repository = repositoryFor(adapter);
    final first = await repository.getUsers(since: null);
    final second = await repository.getUsers(since: first.nextSince);

    expect(first.nextSince, 46);
    expect(second.users.single.login, 'user-46');
    expect(second.nextSince, isNull);
    expect(adapter.requests.last.queryParameters, {'since': 46});
  });

  test('rejects a body that is not a user list', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('{"message":"nope"}', 200),
    );

    await expectLater(
      repositoryFor(adapter).getUsers(since: null),
      throwsA(isA<UnknownFailure>()),
    );
  });

  test('rejects a body that is not JSON', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => ResponseBody.fromString(
        'not-json',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      ),
    );

    await expectLater(
      repositoryFor(adapter).getUsers(since: null),
      throwsA(isA<UnknownFailure>()),
    );
  });

  test('maps 404 to not found', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('{"message":"Not Found"}', 404),
    );

    await expectLater(
      repositoryFor(adapter).getUsers(since: null),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('maps a spent rate limit', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody(
        '{"message":"rate limit"}',
        403,
        headers: {
          'x-ratelimit-remaining': ['0'],
          'x-ratelimit-reset': ['$resetSeconds'],
        },
      ),
    );

    await expectLater(
      repositoryFor(adapter).getUsers(since: null),
      throwsA(
        isA<RateLimitedFailure>().having(
          (failure) => failure.resetAt,
          'resetAt',
          DateTime.fromMillisecondsSinceEpoch(resetSeconds * 1000, isUtc: true),
        ),
      ),
    );
  });

  test('maps a connection error to a network failure', () async {
    final adapter = FakeHttpClientAdapter((options) async {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: Exception('offline'),
      );
    });

    await expectLater(
      repositoryFor(adapter).getUsers(since: null),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('the provider builds the GitHub repository', () {
    final dio = createGithubDio(githubApiConfig, enableLogging: false)
      ..httpClientAdapter = FakeHttpClientAdapter(
        (options) async => jsonBody('[]', 200),
      );
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);
    addTearDown(dio.close);

    expect(container.read(userRepositoryProvider), isA<GithubUserRepository>());
  });

  test('the provider builds the BFF repository when a BFF URL is set', () {
    final container = ProviderContainer(
      overrides: [
        apiConfigProvider.overrideWithValue(
          const ApiConfig(
            baseUrl: 'https://bff.example.com',
            apiVersion: '2026-03-10',
            connectTimeout: Duration(seconds: 10),
            receiveTimeout: Duration(seconds: 20),
            usesBff: true,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(userRepositoryProvider), isA<BffUserRepository>());
  });
}
