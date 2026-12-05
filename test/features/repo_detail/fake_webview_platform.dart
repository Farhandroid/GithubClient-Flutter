import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

final class FakeWebViewPlatform extends WebViewPlatform {
  FakePlatformWebViewController? controller;
  FakePlatformNavigationDelegate? delegate;

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return controller = FakePlatformWebViewController(params);
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    return delegate = FakePlatformNavigationDelegate(params);
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return FakePlatformWebViewWidget(params);
  }
}

final class FakePlatformWebViewController extends PlatformWebViewController {
  new(super.params) : super.implementation();

  JavaScriptMode? javaScriptMode;
  final List<String> javaScriptChannels = [];
  int reloadCount = 0;
  int goBackCount = 0;
  int loadFileCount = 0;
  bool canGoBackValue = false;
  Uri? loaded;
  int loadRequestCount = 0;
  final List<Color> backgroundColors = [];

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {
    this.javaScriptMode = javaScriptMode;
  }

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate delegate,
  ) async {}

  @override
  Future<void> loadRequest(LoadRequestParams params) async {
    loaded = params.uri;
    loadRequestCount += 1;
  }

  @override
  Future<void> loadFile(String absoluteFilePath) async {
    loadFileCount += 1;
  }

  @override
  Future<void> setBackgroundColor(Color color) async {
    backgroundColors.add(color);
  }

  @override
  Future<void> reload() async {
    reloadCount += 1;
  }

  @override
  Future<bool> canGoBack() async => canGoBackValue;

  @override
  Future<void> goBack() async {
    goBackCount += 1;
  }

  @override
  Future<void> addJavaScriptChannel(
    JavaScriptChannelParams javaScriptChannelParams,
  ) async {
    javaScriptChannels.add(javaScriptChannelParams.name);
  }
}

final class FakePlatformNavigationDelegate extends PlatformNavigationDelegate {
  new(super.params) : super.implementation();

  NavigationRequestCallback? onNavigationRequest;
  PageEventCallback? onPageStarted;
  PageEventCallback? onPageFinished;
  WebResourceErrorCallback? onWebResourceError;
  UrlChangeCallback? onUrlChange;

  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback onNavigationRequest,
  ) async {
    this.onNavigationRequest = onNavigationRequest;
  }

  @override
  Future<void> setOnPageStarted(PageEventCallback onPageStarted) async {
    this.onPageStarted = onPageStarted;
  }

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {
    this.onPageFinished = onPageFinished;
  }

  @override
  Future<void> setOnWebResourceError(
    WebResourceErrorCallback onWebResourceError,
  ) async {
    this.onWebResourceError = onWebResourceError;
  }

  @override
  Future<void> setOnUrlChange(UrlChangeCallback onUrlChange) async {
    this.onUrlChange = onUrlChange;
  }
}

final class FakePlatformWebViewWidget extends PlatformWebViewWidget {
  new(super.params) : super.implementation();

  /// What screen readers find in the page.
  static const semanticsLabel = 'Web page';

  /// Takes taps, like the native web view.
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      child: const ColoredBox(
        color: Color(0x00000000),
        child: SizedBox.expand(),
      ),
    );
  }
}
