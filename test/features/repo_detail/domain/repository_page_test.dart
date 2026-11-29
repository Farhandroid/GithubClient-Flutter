import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/repo_detail/domain/repository_page.dart';

void main() {
  test('builds the GitHub page from the owner and the name', () {
    expect(
      repositoryPageUri('octocat', 'Hello-World'),
      Uri.parse('https://github.com/octocat/Hello-World'),
    );
    expect(
      repositoryPageUri('a.b_c-d', 'repo.name'),
      Uri.parse('https://github.com/a.b_c-d/repo.name'),
    );
  });

  test('rejects segments outside the allowed pattern', () {
    expect(repositoryPageUri('', 'name'), isNull);
    expect(repositoryPageUri('owner', ''), isNull);
    expect(repositoryPageUri('own/er', 'name'), isNull);
    expect(repositoryPageUri('owner', 'na me'), isNull);
    expect(repositoryPageUri('owner', 'name?x'), isNull);
    expect(repositoryPageUri('a' * 101, 'name'), isNull);
    expect(repositoryPageUri('owner', '名前'), isNull);
    expect(isRepoPathSegment('a' * 100), isTrue);
  });
}
