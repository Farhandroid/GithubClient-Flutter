import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/config/api_config.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/github_api.dart';
import 'package:github_client_flutter/features/profile/data/github_profile_repository.dart';
import 'package:github_client_flutter/features/profile/data/profile_repository_provider.dart';

import '../../../helpers/fake_http_client_adapter.dart';

void main() {
  const login = 'mojo/mbo';
  const profilePath = '/users/mojo%2Fmbo';
  const resetSeconds = 1700000000;
  const profileJson = '''
{
  "login": "mojo/mbo",
  "name": "Mojo",
  "avatar_url": "https://example.com/1",
  "bio": "Hello",
  "followers": 2,
  "following": 3,
  "public_repos": 4
}
''';
  const reposJson = '''
[
  {
    "id": 1,
    "name": "god",
    "description": "Process monitoring.",
    "language": "Ruby",
    "stargazers_count": 10,
    "updated_at": "2026-01-02T00:00:00Z",
    "fork": false,
    "html_url": "https://github.com/mojo/god"
  },
  {"id": "bad", "name": "nope"},
  {
    "id": 2,
    "name": "old",
    "stargazers_count": 1,
    "updated_at": "not-a-date",
    "fork": false,
    "html_url": "https://github.com/mojo/old"
  }
]
''';

  GithubProfileRepository repositoryFor(FakeHttpClientAdapter adapter) {
    final dio = createGithubDio(githubApiConfig, enableLogging: false)
      ..httpClientAdapter = adapter;
    return GithubProfileRepository(GithubApi(dio));
  }

  test('loads the profile and repositories for an encoded login', () async {
    final adapter = FakeHttpClientAdapter((options) async {
      if (options.path.endsWith('/repos')) {
        return jsonBody(reposJson, 200);
      }
      return jsonBody(profileJson, 200);
    });
    final repository = repositoryFor(adapter);

    final profile = await repository.getProfile(login);
    final repositories = await repository.getRepositories(login);

    expect(adapter.requests.map((request) => request.path), [
      profilePath,
      '$profilePath/repos',
    ]);
    expect(adapter.requests.last.queryParameters, {
      'per_page': 100,
      'sort': 'updated',
    });
    expect(profile.login, login);
    expect(profile.name, 'Mojo');
    expect(profile.followers, 2);
    expect(repositories, hasLength(1));
    expect(repositories.single.name, 'god');
    expect(repositories.single.stars, 10);
    expect(repositories.single.updatedAt, DateTime.utc(2026, 1, 2));
  });

  test('rejects a profile body that is not an object', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('[]', 200),
    );

    await expectLater(
      repositoryFor(adapter).getProfile(login),
      throwsA(isA<UnknownFailure>()),
    );
  });

  test('rejects a profile that is not JSON', () async {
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
      repositoryFor(adapter).getProfile(login),
      throwsA(isA<UnknownFailure>()),
    );
  });

  test('rejects a repository body that is not a list', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('{"message":"nope"}', 200),
    );

    await expectLater(
      repositoryFor(adapter).getRepositories(login),
      throwsA(isA<UnknownFailure>()),
    );
  });

  test('maps 404 to not found', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('{"message":"Not Found"}', 404),
    );

    await expectLater(
      repositoryFor(adapter).getProfile(login),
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
      repositoryFor(adapter).getRepositories(login),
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
      repositoryFor(adapter).getProfile(login),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('the provider builds the GitHub repository', () {
    final dio = createGithubDio(githubApiConfig, enableLogging: false)
      ..httpClientAdapter = FakeHttpClientAdapter(
        (options) async => jsonBody('{}', 200),
      );
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);
    addTearDown(dio.close);

    expect(
      container.read(profileRepositoryProvider),
      isA<GithubProfileRepository>(),
    );
  });
}
