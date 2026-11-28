import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_avatar_cache_manager.g.dart';

/// Null keeps the image package's own cache. Tests override this so avatar
/// loads never open a socket.
@riverpod
BaseCacheManager? userAvatarCacheManager(Ref ref) => null;
