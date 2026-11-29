enum RepoNavigation { loadInWebView, openExternal, block }

RepoNavigation decideRepoNavigation(Uri? uri) {
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    return RepoNavigation.block;
  }
  if (uri.host == 'github.com') {
    return RepoNavigation.loadInWebView;
  }
  return RepoNavigation.openExternal;
}
