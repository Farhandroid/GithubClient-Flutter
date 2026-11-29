enum RepoNavigation { loadInWebView, openExternal, block }

/// Decides where a WebView navigation to [uri] goes.
///
/// Only a main-frame navigation may open the external browser. An iframe
/// from another host is blocked instead, so loading a page cannot launch the
/// browser without a tap.
RepoNavigation decideRepoNavigation(Uri? uri, {required bool isMainFrame}) {
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    return RepoNavigation.block;
  }
  if (uri.host == 'github.com') {
    return RepoNavigation.loadInWebView;
  }
  if (!isMainFrame) {
    return RepoNavigation.block;
  }
  return RepoNavigation.openExternal;
}
