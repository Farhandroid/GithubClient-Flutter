import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/router/app_router.dart';
import 'package:github_client_flutter/app/router/app_routes.dart';
import 'package:go_router/go_router.dart';

void main() {
  test('route constants match the agreed paths', () {
    expect(AppRoutes.userList, '/');
    expect(AppRoutes.userProfile, '/users/:login');
  });

  test('profilePath encodes the login', () {
    expect(AppRoutes.profilePath('mojombo'), '/users/mojombo');
    expect(AppRoutes.profilePath('mojo/mbo'), '/users/mojo%2Fmbo');
    expect(AppRoutes.profilePath('a b'), '/users/a%20b');
  });

  test('repoDetailPath validates and encodes both segments', () {
    expect(AppRoutes.repoDetail, '/repos/:owner/:name');
    expect(
      AppRoutes.repoDetailPath('octocat', 'Hello-World'),
      '/repos/${Uri.encodeComponent('octocat')}/${Uri.encodeComponent('Hello-World')}',
    );
    expect(
      AppRoutes.repoDetailPath('a.b_c-d', 'repo.name'),
      '/repos/a.b_c-d/repo.name',
    );
    expect(AppRoutes.repoDetailPath('own/er', 'name'), isNull);
    expect(AppRoutes.repoDetailPath('owner', 'na me'), isNull);
    expect(AppRoutes.repoDetailPath('', 'name'), isNull);
    expect(AppRoutes.repoDetailPath('a' * 101, 'name'), isNull);
  });

  test('router provider starts at the user list', () {
    final container = ProviderContainer.test();

    final router = container.read(appRouterProvider);

    expect(router, isA<GoRouter>());
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.userList);
  });
}
