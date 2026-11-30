import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/repo_detail/domain/navigation_policy.dart';

void main() {
  RepoNavigation decide(String value, {bool isMainFrame = true}) {
    return decideRepoNavigation(Uri.tryParse(value), isMainFrame: isMainFrame);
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
    expect(decide('http://['), RepoNavigation.block);
    expect(decideRepoNavigation(null, isMainFrame: true), RepoNavigation.block);
  });

  test('loads github.com iframes and blocks every other iframe', () {
    expect(
      decide('https://github.com/octocat/Hello-World', isMainFrame: false),
      RepoNavigation.loadInWebView,
    );
    expect(
      decide('https://viewscreen.githubusercontent.com/x', isMainFrame: false),
      RepoNavigation.block,
    );
    expect(
      decide('https://example.com', isMainFrame: false),
      RepoNavigation.block,
    );
    expect(
      decide('http://github.com/octocat', isMainFrame: false),
      RepoNavigation.block,
    );
  });
}
