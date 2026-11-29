import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/repo_detail/domain/navigation_policy.dart';

void main() {
  RepoNavigation decide(String value) {
    return decideRepoNavigation(Uri.tryParse(value));
  }

  test('loads https pages on github.com', () {
    expect(
      decide('https://github.com/flutter/flutter'),
      RepoNavigation.loadInWebView,
    );
    expect(decide('https://github.com'), RepoNavigation.loadInWebView);
    expect(
      decide('https://GITHUB.COM/Flutter/flutter'),
      RepoNavigation.loadInWebView,
    );
  });

  test('opens other https hosts in the external browser', () {
    expect(
      decide('https://gist.github.com/owner/id'),
      RepoNavigation.openExternal,
    );
    expect(decide('https://www.github.com'), RepoNavigation.openExternal);
    expect(decide('https://github.com.evil.com'), RepoNavigation.openExternal);
    expect(decide('https://example.com'), RepoNavigation.openExternal);
  });

  test('blocks anything that is not https', () {
    expect(decide('http://github.com/flutter/flutter'), RepoNavigation.block);
    expect(decide('javascript:alert(1)'), RepoNavigation.block);
    expect(decide('data:text/html,hello'), RepoNavigation.block);
    expect(
      decide('intent://scan/#Intent;scheme=zxing;end'),
      RepoNavigation.block,
    );
    expect(decide('file:///etc/passwd'), RepoNavigation.block);
    expect(decide('ftp://github.com'), RepoNavigation.block);
    expect(
      decideRepoNavigation(Uri.tryParse('http://[')),
      RepoNavigation.block,
    );
    expect(decideRepoNavigation(null), RepoNavigation.block);
  });
}
