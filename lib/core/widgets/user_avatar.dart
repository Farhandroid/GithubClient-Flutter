import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:material_ui/material_ui.dart';

/// Avatar with a letter when the image is missing. Circular unless a
/// [radius] is given, which makes it a rounded square.
final class UserAvatar extends ConsumerWidget {
  const new({
    required this.imageUrl,
    required this.login,
    required this.size,
    this.radius,
    super.key,
  });

  final String imageUrl;
  final String login;
  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallback = _LetterFallback(login: login);
    final cornerRadius = radius;
    final image = CachedNetworkImage(
      cacheManager: ref.watch(userAvatarCacheManagerProvider),
      errorWidget: (_, _, _) => fallback,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      fit: BoxFit.cover,
      height: size,
      imageUrl: imageUrl,
      placeholder: (_, _) => fallback,
      width: size,
    );
    return SizedBox.square(
      dimension: size,
      child: cornerRadius == null
          ? ClipOval(child: image)
          : ClipRRect(
              borderRadius: BorderRadius.circular(cornerRadius),
              child: image,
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
