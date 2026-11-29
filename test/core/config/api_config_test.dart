import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/config/api_config.dart';

void main() {
  test('uses the public GitHub API when no BFF URL is set', () {
    expect(resolveApiConfig(), githubApiConfig);
    expect(resolveApiConfig().usesBff, isFalse);
  });

  test('accepts an https origin and drops one trailing slash', () {
    final config = resolveApiConfig(bffBaseUrl: 'https://bff.example.com/');

    expect(config.baseUrl, 'https://bff.example.com');
    expect(config.usesBff, isTrue);
    expect(config.apiVersion, githubApiConfig.apiVersion);
    expect(
      resolveApiConfig(bffBaseUrl: 'https://bff.example.com:8443').baseUrl,
      'https://bff.example.com:8443',
    );
  });

  test('rejects a URL that is not an https origin', () {
    for (final url in [
      'http://bff.example.com',
      'https://user:secret@bff.example.com',
      'https://bff.example.com/stage',
      'https://bff.example.com?x=1',
      'not a url',
    ]) {
      expect(() => resolveApiConfig(bffBaseUrl: url), throwsStateError);
    }
  });
}
