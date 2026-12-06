import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/app/theme/app_text_lines.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/page_backdrop.dart';
import 'package:github_client_flutter/core/widgets/soft_icon_button.dart';
import 'package:github_client_flutter/core/widgets/state_announcement.dart';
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
  Color? _webBackground;

  @override
  void initState() {
    super.initState();
    _pageUri = repositoryPageUri(widget.owner, widget.name);
    if (_pageUri == null) {
      _showSkeleton = false;
      return;
    }
    _controller = WebViewController();
    _loading = true;
    unawaited(_openPage());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncWebBackground();
  }

  @override
  void dispose() {
    _hideSkeleton?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = _pageUri;

    return PopScope(
      canPop: !_webCanGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          unawaited(_goBack());
        }
      },
      child: Scaffold(
        body: PageBackdrop(
          child: SafeArea(
            child: Column(
              children: [
                _RepoDetailHeader(
                  owner: widget.owner,
                  name: widget.name,
                  onBack: () => unawaited(_goBack()),
                  onOpenInBrowser: page == null
                      ? null
                      : () =>
                            unawaited(ref.read(externalUrlProvider).open(page)),
                  onReload: _controller == null ? null : _reload,
                ),
                const SizedBox(height: AppSpacing.md),
                if (_loading && _firstPageFinished && !_error)
                  StateAnnouncement(
                    message: context.l10n.commonLoading,
                    child: LinearProgressIndicator(
                      semanticsLabel: context.l10n.commonLoading,
                    ),
                  ),
                Expanded(child: _body(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_pageUri == null) {
      return StateMessage.error(message: context.l10n.repoDetailInvalidPath);
    }
    if (_error) {
      return StateMessage.error(
        message: context.l10n.repoDetailLoadError,
        onRetry: _reload,
      );
    }

    final controller = _controller;
    if (controller == null) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        // Under the skeleton the page is hidden, so screen readers must not
        // reach it either.
        ExcludeSemantics(
          excluding: !_firstPageFinished,
          child: WebViewWidget(controller: controller),
        ),
        if (_showSkeleton)
          Positioned.fill(
            // Fading out after the first page: the page is ready to use.
            child: IgnorePointer(
              ignoring: _firstPageFinished,
              child: ExcludeSemantics(
                excluding: _firstPageFinished,
                child: AnimatedOpacity(
                  opacity: _firstPageFinished ? 0 : 1,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : _revealDuration,
                  child: ColoredBox(
                    color: Theme.of(context).colorScheme.surface,
                    child: const RepoDetailSkeleton(),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// The native web view paints white until GitHub's page draws, which
  /// flashes on Night during the route transition.
  void _syncWebBackground() {
    final controller = _controller;
    final surface = Theme.of(context).colorScheme.surface;
    if (controller == null || surface == _webBackground) {
      return;
    }
    _webBackground = surface;
    unawaited(controller.setBackgroundColor(surface));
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

final class _RepoDetailHeader extends StatelessWidget {
  const new({
    required this.owner,
    required this.name,
    required this.onBack,
    required this.onOpenInBrowser,
    required this.onReload,
  });

  final String owner;
  final String name;
  final VoidCallback onBack;
  final VoidCallback? onOpenInBrowser;
  final VoidCallback? onReload;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Row(
        children: [
          SoftIconButton(
            icon: Icons.chevron_left_rounded,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: onBack,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            // One heading node, so the name is always read before the owner
            // and both name the route.
            child: MergeSemantics(
              child: Semantics(
                header: true,
                namesRoute: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: AppTextLines.name(textScaler),
                      overflow: AppTextLines.nameOverflow(textScaler),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      owner,
                      maxLines: AppTextLines.name(textScaler),
                      overflow: AppTextLines.nameOverflow(textScaler),
                      style: theme.extension<AppTextStyles>()?.monoSmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          SoftIconButton(
            icon: Icons.open_in_new_rounded,
            tooltip: l10n.repoDetailOpenInBrowser,
            onPressed: onOpenInBrowser,
          ),
          const SizedBox(width: AppSpacing.sm),
          SoftIconButton(
            icon: Icons.refresh_rounded,
            tooltip: l10n.repoDetailReload,
            onPressed: onReload,
          ),
        ],
      ),
    );
  }
}
