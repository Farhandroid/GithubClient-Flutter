import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_config.g.dart';

/// Where and how the app calls the public GitHub API.
class ApiConfig {
  const new({
    required this.baseUrl,
    required this.apiVersion,
    required this.connectTimeout,
    required this.receiveTimeout,
    this.usesBff = false,
  });

  /// HTTPS origin. No path.
  final String baseUrl;

  /// Value of `X-GitHub-Api-Version`.
  final String apiVersion;

  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// True when [baseUrl] is the BFF instead of `https://api.github.com`.
  final bool usesBff;
}

/// Public API only. A token does not belong here.
const ApiConfig githubApiConfig = ApiConfig(
  baseUrl: 'https://api.github.com',
  apiVersion: '2026-03-10',
  connectTimeout: Duration(seconds: 10),
  receiveTimeout: Duration(seconds: 20),
);

/// Uses [bffBaseUrl] when it is set.
/// An empty value keeps the public GitHub API.
ApiConfig resolveApiConfig({
  String bffBaseUrl = const String.fromEnvironment('BFF_BASE_URL'),
}) {
  if (bffBaseUrl.isEmpty) {
    return githubApiConfig;
  }

  final uri = Uri.tryParse(bffBaseUrl);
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

  final origin = Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
  );
  return ApiConfig(
    baseUrl: origin.toString(),
    apiVersion: githubApiConfig.apiVersion,
    connectTimeout: githubApiConfig.connectTimeout,
    receiveTimeout: githubApiConfig.receiveTimeout,
    usesBff: true,
  );
}

@riverpod
ApiConfig apiConfig(Ref ref) => resolveApiConfig();
