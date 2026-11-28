import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_config.g.dart';

/// Where and how the app calls the public GitHub API.
class ApiConfig {
  const new({
    required this.baseUrl,
    required this.apiVersion,
    required this.connectTimeout,
    required this.receiveTimeout,
  });

  /// HTTPS origin. No path.
  final String baseUrl;

  /// Value of `X-GitHub-Api-Version`.
  final String apiVersion;

  final Duration connectTimeout;
  final Duration receiveTimeout;
}

/// Public API only. A token, if one is added later, does not belong here.
const ApiConfig githubApiConfig = ApiConfig(
  baseUrl: 'https://api.github.com',
  apiVersion: '2026-03-10',
  connectTimeout: Duration(seconds: 10),
  receiveTimeout: Duration(seconds: 20),
);

@riverpod
ApiConfig apiConfig(Ref ref) => githubApiConfig;
