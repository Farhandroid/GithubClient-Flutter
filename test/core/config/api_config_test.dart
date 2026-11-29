import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/config/api_config.dart';

void main() {
  test('the app uses the committed BFF URL', () {
    expect(bffApiConfig.baseUrl, bffBaseUrl);
    expect(bffBaseUrl, startsWith('https://'));
    expect(
      bffBaseUrl,
      'https://80r0confq7.execute-api.ap-northeast-1.amazonaws.com',
    );
    expect(() => requireHttpsOrigin(bffBaseUrl), returnsNormally);
  });

  test('rejects a URL that is not an https origin', () {
    for (final url in [
      'http://bff.example.com',
      'https://user:secret@bff.example.com',
      'https://bff.example.com/stage',
      'https://bff.example.com?x=1',
      'https://bff.example.com#token',
      'not a url',
    ]) {
      expect(() => requireHttpsOrigin(url), throwsStateError);
    }
  });
}
