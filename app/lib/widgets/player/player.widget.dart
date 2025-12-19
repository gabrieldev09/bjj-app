import 'package:app/widgets/player/vimeo_player.dart';
import 'package:flutter/material.dart';

class PlayerWidget extends StatefulWidget {
  final String videoUrl;
  final VoidCallback? onFinish;
  final VoidCallback? onPlay;
  final VoidCallback? onPause;

  /// Controller opcional para controle externo
  final PlayerWidgetController? controller;

  const PlayerWidget({
    super.key,
    required this.videoUrl,
    this.controller,
    this.onFinish,
    this.onPlay,
    this.onPause,
  });

  @override
  State<PlayerWidget> createState() => _PlayerWidgetState();
}

class _PlayerWidgetState extends State<PlayerWidget> {
  // Controller interno — repassa comandos ao Vimeo
  final VimeoVideoPlayerController _vimeoCtrl = VimeoVideoPlayerController();

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(this);
  }

  @override
  void didUpdateWidget(covariant PlayerWidget oldWidget) {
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

  // Métodos que o PlayerWidgetController chama -----------------------------
  Future<void> _play() => _vimeoCtrl.play();

  Future<void> _pause() => _vimeoCtrl.pause();

  // ------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final Uri? videoUri = Uri.tryParse(widget.videoUrl);
    final videoId = videoUri?.pathSegments.last ?? '';

    return VimeoVideoPlayer(
      videoId: videoId,
      showControls: true,
      showTitle: false,
      showByline: false,
      isAutoPlay: true,
      enableDNT: false,
      startFullScreen: true,
      controller: _vimeoCtrl,
      onFinish: widget.onFinish,
      onPlay: widget.onPlay,
      onPause: widget.onPause,
    );
  }
}

/// Use-o para controlar o `PlayerWidget` de fora
class PlayerWidgetController {
  _PlayerWidgetState? _state;

  /// Dá *play* no vídeo
  Future<void> play() async => _state?._play();

  /// Dá *pause* no vídeo
  Future<void> pause() async => _state?._pause();

  // gerenciamento interno
  void _attach(_PlayerWidgetState s) => _state = s;

  void _detach(_PlayerWidgetState s) {
    if (_state == s) _state = null;
  }
}
