import 'package:dio/dio.dart';
import 'package:github_client_flutter/core/config/api_config.dart';

/// Sets the two headers GitHub's REST API requires.
///
/// Also drops `Authorization`. This app uses the public API and must not
/// send a token.
class GithubHeadersInterceptor extends Interceptor {
  new(this.config);

  final ApiConfig config;

  static const accept = 'application/vnd.github+json';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept'] = accept;
    options.headers['X-GitHub-Api-Version'] = config.apiVersion;
    options.headers.remove('Authorization');
    handler.next(options);
  }
}
