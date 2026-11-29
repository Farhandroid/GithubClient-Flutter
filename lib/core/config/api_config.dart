import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_config.g.dart';

/// The deployed BFF. This URL is not a secret.
const String bffBaseUrl =
    'https://80r0confq7.execute-api.ap-northeast-1.amazonaws.com';

class ApiConfig {
  const new({
    required this.baseUrl,
    required this.connectTimeout,
    required this.receiveTimeout,
  });

  /// HTTPS origin. No userinfo, query, fragment, or path.
  final String baseUrl;

  final Duration connectTimeout;
  final Duration receiveTimeout;
}

const ApiConfig bffApiConfig = ApiConfig(
  baseUrl: bffBaseUrl,
  connectTimeout: Duration(seconds: 10),
  receiveTimeout: Duration(seconds: 20),
);

/// Throws unless [url] is an https origin.
///
/// A trailing slash is the only allowed path. Userinfo, a query, and a
/// fragment are rejected so a secret cannot ride in the URL.
void requireHttpsOrigin(String url) {
  final uri = Uri.tryParse(url);
  final path = uri?.path ?? '';
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      (path.isNotEmpty && path != '/')) {
    throw StateError('The BFF base URL must be an HTTPS origin.');
  }
}

@riverpod
ApiConfig apiConfig(Ref ref) {
  requireHttpsOrigin(bffBaseUrl);
  return bffApiConfig;
}
