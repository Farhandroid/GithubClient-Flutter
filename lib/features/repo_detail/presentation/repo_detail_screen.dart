import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/state_message.dart';
import 'package:github_client_flutter/features/repo_detail/domain/navigation_policy.dart';
import 'package:github_client_flutter/features/repo_detail/domain/repository_page.dart';
import 'package:github_client_flutter/features/repo_detail/presentation/external_url.dart';
import 'package:github_client_flutter/features/repo_detail/presentation/widgets/repo_detail_skeleton.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

const _revealDuration = Duration(milliseconds: 200);

/// NSURLErrorCancelled. iOS reports it when a newer navigation replaces a
/// load that has not finished. Android does not use this code.
const _cancelledLoadErrorCode = -999;

class RepoDetailScreen extends ConsumerStatefulWidget {
  const new({required this.owner, required this.name, super.key});

  final String owner;
  final String name;

  @override
  ConsumerState<RepoDetailScreen> createState() => _RepoDetailScreenState();
}

class _RepoDetailScreenState extends ConsumerState<RepoDetailScreen> {
  WebViewController? _controller;
  Uri? _pageUri;
  var _error = false;
  var _loading = false;
  var _firstPageFinished = false;
  var _showSkeleton = true;
  var _webCanGoBack = false;
  Timer? _hideSkeleton;

  @override
  void initState() {
    super.initState();
    _pageUri = repositoryPageUri(widget.owner, widget.name);
    if (_pageUri == null) {
      _error = true;
      _showSkeleton = false;
      return;
    }
    _controller = WebViewController();
    _loading = true;
    unawaited(_openPage());
  }

  @override
  void dispose() {
    _hideSkeleton?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final page = _pageUri;

    return PopScope(
      canPop: !_webCanGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          unawaited(_goBack());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => unawaited(_goBack())),
          title: Text(
            widget.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              tooltip: l10n.repoDetailOpenInBrowser,
              onPressed: page == null
                  ? null
                  : () => unawaited(ref.read(externalUrlProvider).open(page)),
              icon: const Icon(Icons.open_in_new_rounded),
            ),
            IconButton(
              tooltip: l10n.repoDetailReload,
              onPressed: _controller == null ? null : _reload,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (_loading && _firstPageFinished && !_error)
                const LinearProgressIndicator(),
              Expanded(child: _body(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_error) {
      return StateMessage.error(
        message: context.l10n.repoDetailLoadError,
        onRetry: _controller == null ? () {} : _reload,
      );
    }

    final controller = _controller;
    if (controller == null) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        WebViewWidget(controller: controller),
        if (_showSkeleton)
          AnimatedOpacity(
            opacity: _firstPageFinished ? 0 : 1,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : _revealDuration,
            child: const RepoDetailSkeleton(),
          ),
      ],
    );
  }

  Future<void> _openPage() async {
    final controller = _controller;
    final page = _pageUri;
    if (controller == null || page == null) {
      return;
    }
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    if (!mounted) {
      return;
    }
    await controller.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: _onNavigation,
        onPageStarted: _onPageStarted,
        onPageFinished: _onPageFinished,
        onWebResourceError: _onWebResourceError,
        // GitHub changes pages with the History API, which does not finish a
        // page load, so the back state is also synced on every URL change.
        onUrlChange: (_) => unawaited(_syncHistory()),
      ),
    );
    if (!mounted) {
      return;
    }
    await controller.loadRequest(page);
  }

  Future<NavigationDecision> _onNavigation(NavigationRequest request) async {
    final uri = Uri.tryParse(request.url);
    switch (decideRepoNavigation(uri, isMainFrame: request.isMainFrame)) {
      case RepoNavigation.loadInWebView:
        return NavigationDecision.navigate;
      case RepoNavigation.openExternal:
        if (uri != null) {
          await ref.read(externalUrlProvider).open(uri);
        }
        return NavigationDecision.prevent;
      case RepoNavigation.block:
        return NavigationDecision.prevent;
    }
  }

  void _onPageStarted(String url) {
    if (!mounted) {
      return;
    }
    setState(() {
      _loading = true;
      _error = false;
    });
  }

  void _onPageFinished(String url) {
    if (!mounted) {
      return;
    }
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    // Android still reports a failed load as finished, so this must not
    // clear the error. A new load clears it in _onPageStarted.
    setState(() {
      _loading = false;
      _firstPageFinished = true;
      if (reduceMotion) {
        _showSkeleton = false;
      }
    });
    if (!reduceMotion && _showSkeleton) {
      _hideSkeleton?.cancel();
      _hideSkeleton = Timer(_revealDuration, () {
        if (mounted) {
          setState(() => _showSkeleton = false);
        }
      });
    }
    unawaited(_syncHistory());
  }

  void _onWebResourceError(WebResourceError error) {
    final isCancelledLoad = error.errorCode == _cancelledLoadErrorCode;
    if (error.isForMainFrame == false || isCancelledLoad || !mounted) {
      return;
    }
    setState(() {
      _error = true;
      _loading = false;
    });
  }

  void _reload() {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    setState(() {
      _error = false;
      _loading = true;
    });
    unawaited(controller.reload());
  }

  Future<void> _goBack() async {
    final controller = _controller;
    if (controller != null && await controller.canGoBack()) {
      await controller.goBack();
      await _syncHistory();
      return;
    }
    if (mounted) {
      context.pop();
    }
  }

  Future<void> _syncHistory() async {
    final controller = _controller;
    if (controller == null || !mounted) {
      return;
    }
    final canGoBack = await controller.canGoBack();
    if (!mounted) {
      return;
    }
    setState(() => _webCanGoBack = canGoBack);
  }
}
