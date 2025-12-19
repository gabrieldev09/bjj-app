// vimeo_player_warmup.dart
import 'dart:async';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'vimeo_player_asset_loader.dart';

class VimeoPlayerWarmUp {
  static final VimeoPlayerWarmUp instance = VimeoPlayerWarmUp._();
  VimeoPlayerWarmUp._();

  HeadlessInAppWebView? _headless;
  bool get hasWarmWebView => _headless != null;

  Future<void> warmUp() async {
    if (_headless != null && _headless!.isRunning()) return;

    final playerJs = await VimeoPlayerAssetLoader.instance.loadJs();

    _headless = HeadlessInAppWebView(
      initialData: InAppWebViewInitialData(
        data: _bootstrapHtml(playerJs),
        baseUrl: WebUri('https://player.vimeo.com'),
      ),
      initialSettings: InAppWebViewSettings(
        cacheEnabled: true,
        clearCache: false,
        useHybridComposition: true,
        javaScriptEnabled: true,
        mediaPlaybackRequiresUserGesture: true,
      ),
    );
    await _headless!.run();
  }

  InAppWebView attach({
    required Function(InAppWebViewController) onWebViewCreated,
  }) {
    final headless = _headless!;
    _headless = null;
    unawaited(warmUp()); // reacende em background

    return InAppWebView(
      headlessWebView: headless,
      onWebViewCreated: onWebViewCreated,
    );
  }

  static String _bootstrapHtml(String playerJs) => '''
<!DOCTYPE html><html><head>
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>html,body{margin:0;padding:0;height:100%;background:#000;}</style>
<script>$playerJs</script>
</head><body></body></html>
''';
}
