import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:mocktail/mocktail.dart';

class OfflineCacheManager extends Mock implements CacheManager {
  new() {
    when(
      () => getFileStream(
        any(),
        headers: any(named: 'headers'),
        key: any(named: 'key'),
        withProgress: any(named: 'withProgress'),
      ),
    ).thenAnswer((_) => const Stream<FileResponse>.empty());
  }
}
