import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/config/api_config.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/bff_api.dart';
import 'package:github_client_flutter/features/profile/data/bff_profile_repository.dart';
import 'package:github_client_flutter/features/profile/data/profile_repository_provider.dart';

import '../../../helpers/fake_http_client_adapter.dart';

void main() {
  const login = 'mojo/mbo';

  BffProfileRepository repositoryFor(FakeHttpClientAdapter adapter) {
    final dio = createBffDio(bffApiConfig, enableLogging: false)
      ..httpClientAdapter = adapter;
    return BffProfileRepository(BffApi(dio));
  }

  test('loads the profile and repositories from one response', () async {
    final adapter = FakeHttpClientAdapter((options) async {
      return jsonBody('''
{
  "profile": {
    "login": "mojo/mbo",
    "name": "Mojo",
    "avatar_url": "https://example.com/1",
    "bio": "Hello",
    "followers": 2,
    "following": 3,
    "public_repos": 4,
    "email": "hidden@example.com"
  },
  "repositories": [
    {
      "id": 1,
      "name": "god",
      "description": "Process monitoring.",
      "language": "Ruby",
      "stargazers_count": 10,
      "updated_at": "2026-01-02T00:00:00Z",
      "fork": true,
      "html_url": "https://github.com/mojo/god",
      "owner": {"login": "mojo"}
    },
    {"id": "bad"}
  ]
}
''', 200);
    });

    final details = await repositoryFor(adapter).getProfileDetails(login);

    expect(adapter.requests.single.path, '/users/mojo%2Fmbo/profile');
    expect(
      adapter.requests.single.headers.containsKey('Authorization'),
      isFalse,
    );
    expect(details.profile.login, login);
    expect(details.repositories, hasLength(1));
    expect(details.repositories.single.isFork, isTrue);
    expect(details.repositories.single.name, 'god');
  });

  test('rejects a body that is not the profile envelope', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('{"profile":[]}', 200),
    );
    await expectLater(
      repositoryFor(adapter).getProfileDetails(login),
      throwsA(isA<UnknownFailure>()),
    );
  });

  test('maps 404 to not found', () async {
    final adapter = FakeHttpClientAdapter(
      (options) async => jsonBody('{"error":"not_found"}', 404),
    );
    await expectLater(
      repositoryFor(adapter).getProfileDetails(login),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('the provider builds the BFF repository', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(profileRepositoryProvider),
      isA<BffProfileRepository>(),
    );
  });
}
