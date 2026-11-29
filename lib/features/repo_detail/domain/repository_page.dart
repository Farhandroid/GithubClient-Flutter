final _segment = RegExp(r'^[A-Za-z0-9._-]{1,100}$');

bool isRepoPathSegment(String value) => _segment.hasMatch(value);

Uri? repositoryPageUri(String owner, String name) {
  if (!isRepoPathSegment(owner) || !isRepoPathSegment(name)) {
    return null;
  }
  return Uri.parse('https://github.com/$owner/$name');
}
