import 'package:github_client_flutter/app/router/app_routes.dart';
import 'package:github_client_flutter/features/profile/presentation/profile_screen.dart';
import 'package:github_client_flutter/features/repo_detail/presentation/repo_detail_screen.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.userList,
    routes: [
      GoRoute(
        path: AppRoutes.userList,
        builder: (context, state) => const UserListScreen(),
      ),
      GoRoute(
        path: AppRoutes.userProfile,
        builder: (context, state) {
          final login = state.pathParameters['login'] ?? '';
          return ProfileScreen(login: login);
        },
      ),
      GoRoute(
        path: AppRoutes.repoDetail,
        builder: (context, state) {
          return RepoDetailScreen(
            owner: state.pathParameters['owner'] ?? '',
            name: state.pathParameters['name'] ?? '',
          );
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);

  return router;
}
