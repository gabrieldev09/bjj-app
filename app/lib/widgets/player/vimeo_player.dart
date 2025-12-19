import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Controlador externo: chame `play()` e `pause()` onde o widget for usado.
class VimeoVideoPlayerController {
  _VimeoVideoPlayerState? _state;

  /// Toca o vídeo (ignora se ainda não estiver pronto).
  Future<void> play() async => _state?._js('player.play();');

  /// Pausa o vídeo.
  Future<void> pause() async => _state?._js('player.pause();');

  // Ligado/desligado internamente
  void _attach(_VimeoVideoPlayerState s) => _state = s;

  void _detach(_VimeoVideoPlayerState s) {
    if (_state == s) _state = null;
  }
}

/// Vimeo video player with customizable controls and event callbacks.
/// Agora aceita [controller] para controlar play/pause externamente.
class VimeoVideoPlayer extends StatefulWidget {
  /// ID do vídeo no Vimeo (obrigatório)
  final String videoId;

  // ─── Opções de reprodução ────────────────────────────────────────────────
  final bool isAutoPlay;
  final bool isLooping;
  final bool isMuted;

  // ─── Visibilidade de controles/título/autoria ────────────────────────────
  final bool showTitle;
  final bool showByline;
  final bool showControls;

  /// Ativa o modo Do-Not-Track do Vimeo
  final bool enableDNT;

  /// Cor de fundo do WebView
  final Color backgroundColor;

  /// Inicia o player em tela cheia
  final bool startFullScreen;

  /// Controlador externo (opcional)
  final VimeoVideoPlayerController? controller;

  // ─── Callbacks do player ─────────────────────────────────────────────────
  final VoidCallback? onReady;
  final VoidCallback? onPlay;
  final VoidCallback? onPause;
  final VoidCallback? onFinish;
  final VoidCallback? onSeek;

  // ─── Callbacks do WebView ────────────────────────────────────────────────
  final Function(InAppWebViewController controller)? onInAppWebViewCreated;
  final Function(InAppWebViewController controller, WebUri? url)?
  onInAppWebViewLoadStart;
  final Function(InAppWebViewController controller, WebUri? url)?
  onInAppWebViewLoadStop;
  final Function(
    InAppWebViewController controller,
    WebResourceRequest request,
    WebResourceError error,
  )?
  onInAppWebViewReceivedError;

  VimeoVideoPlayer({
    super.key,
    required this.videoId,
    this.isAutoPlay = false,
    this.isLooping = false,
    this.isMuted = false,
    this.showTitle = false,
    this.showByline = false,
    this.showControls = true,
    this.enableDNT = true,
    this.backgroundColor = Colors.black,
    this.startFullScreen = false,
    this.controller,
    this.onReady,
    this.onPlay,
    this.onPause,
    this.onFinish,
    this.onSeek,
    this.onInAppWebViewCreated,
    this.onInAppWebViewLoadStart,
    this.onInAppWebViewLoadStop,
    this.onInAppWebViewReceivedError,
  }) : assert(videoId.isNotEmpty, 'videoId cannot be empty!');

  @override
  State<VimeoVideoPlayer> createState() => _VimeoVideoPlayerState();
}

class _VimeoVideoPlayerState extends State<VimeoVideoPlayer> {
  InAppWebViewController? _web;

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(this);
  }

  @override
  void didUpdateWidget(covariant VimeoVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
    }
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    super.dispose();
  }

  // Executa JS no player já carregado
  Future<void> _js(String js) async {
    if (_web != null) {
      try {
        await _web!.evaluateJavascript(source: js);
      } catch (_) {
        // ignora se player ainda não estiver pronto
      }
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Container(
      color: widget.backgroundColor,
      child: InAppWebView(
        initialSettings: InAppWebViewSettings(
          mediaPlaybackRequiresUserGesture: !widget.isAutoPlay,
          allowsInlineMediaPlayback: !widget.startFullScreen,
          useHybridComposition: true,
          transparentBackground: true,
        ),
        initialData: InAppWebViewInitialData(
          data: _buildHtmlContent(),
          baseUrl: WebUri('https://player.vimeo.com'),
        ),
        // ─── Callbacks ──────────────────────────────────────────────────────
        onWebViewCreated: (controller) {
          _web = controller;
          widget.onInAppWebViewCreated?.call(controller);
        },
        onConsoleMessage: (controller, consoleMessage) {
          final message = consoleMessage.message;
          dev.log('onConsoleMessage :: $message');
          if (message.startsWith('vimeo:')) {
            _manageVimeoPlayerEvent(message.substring(6));
          }
        },
        onLoadStart: widget.onInAppWebViewLoadStart,
        onLoadStop: widget.onInAppWebViewLoadStop,
        onReceivedError: widget.onInAppWebViewReceivedError,
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HTML
  // ─────────────────────────────────────────────────────────────────────────
  String _buildHtmlContent() {
    final fullScreenFlag = widget.startFullScreen ? 'true' : 'false';
    final bg = _colorToHex(widget.backgroundColor);

    return '''
<!DOCTYPE html>
<html>
  <head>
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <style>
      html,body { margin:0; padding:0; background:$bg; height:100%; }
      iframe{ position:absolute; top:0; left:0; width:100%; height:100%; }
    </style>
    <script src="https://player.vimeo.com/api/player.js"></script>
  </head>
  <body>
    <iframe id="player"
            src="${_buildIframeUrl()}"
            frameborder="0"
            allow="autoplay; fullscreen; picture-in-picture"
            allowfullscreen
            webkitallowfullscreen
            mozallowfullscreen>
    </iframe>

    <script>
      const shouldStartFullscreen = $fullScreenFlag;
      const player = new Vimeo.Player('player');

      function tryFullscreen(){
        if(shouldStartFullscreen){
          player.requestFullscreen().catch(()=>{});
        }
      }

      player.ready().then(() => {
        console.log('vimeo:onReady');
        tryFullscreen();
      });

      player.on('play',   () => console.log('vimeo:onPlay'));
      player.on('pause',  () => console.log('vimeo:onPause'));
      player.on('ended',  () => console.log('vimeo:onFinish'));
      player.on('seeked', () => console.log('vimeo:onSeek'));
    </script>
  </body>
</html>
''';
  }

  String _buildIframeUrl() =>
      'https://player.vimeo.com/video/${widget.videoId}?'
      'autoplay=${widget.isAutoPlay}'
      '&loop=${widget.isLooping}'
      '&muted=${widget.isMuted}'
      '&title=${widget.showTitle}'
      '&byline=${widget.showByline}'
      '&controls=${widget.showControls}'
      '&dnt=${widget.enableDNT}'
      '&like=0&share=0&watchlater=0';

  // ─────────────────────────────────────────────────────────────────────────
  // Eventos
  // ─────────────────────────────────────────────────────────────────────────
  void _manageVimeoPlayerEvent(String event) {
    switch (event) {
      case 'onReady':
        widget.onReady?.call();
        break;
      case 'onPlay':
        widget.onPlay?.call();
        break;
      case 'onPause':
        widget.onPause?.call();
        break;
      case 'onFinish':
        widget.onFinish?.call();
        break;
      case 'onSeek':
        widget.onSeek?.call();
        break;
    }
  }

  // Converte cor para #RRGGBB
  String _colorToHex(Color color) =>
      '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
}
