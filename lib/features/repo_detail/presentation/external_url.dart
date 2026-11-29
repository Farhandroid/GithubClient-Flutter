import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

final externalUrlProvider = Provider<ExternalUrl>((ref) {
  return const UrlLauncherExternalUrl();
});

abstract interface class ExternalUrl {
  Future<bool> open(Uri uri);
}

final class UrlLauncherExternalUrl implements ExternalUrl {
  const new();

  @override
  Future<bool> open(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
