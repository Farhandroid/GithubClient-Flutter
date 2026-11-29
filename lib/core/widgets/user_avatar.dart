import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:material_ui/material_ui.dart';

/// Round avatar with a letter when the image is missing.
final class UserAvatar extends ConsumerWidget {
  const new({
    required this.imageUrl,
    required this.login,
    required this.size,
    super.key,
  });

  final String imageUrl;
  final String login;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallback = _LetterFallback(login: login);
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: CachedNetworkImage(
          cacheManager: ref.watch(userAvatarCacheManagerProvider),
          errorWidget: (_, _, _) => fallback,
          fadeInDuration: Duration.zero,
          fadeOutDuration: Duration.zero,
          fit: BoxFit.cover,
          height: size,
          imageUrl: imageUrl,
          placeholder: (_, _) => fallback,
          width: size,
        ),
      ),
    );
  }
}

final class _LetterFallback extends StatelessWidget {
  const new({required this.login});

  final String login;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final letter = login.isEmpty ? '' : login[0].toUpperCase();

    return ColoredBox(
      color: theme.colorScheme.primaryContainer,
      child: Center(
        child: Text(
          letter,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
