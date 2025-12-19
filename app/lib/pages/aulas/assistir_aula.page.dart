import 'dart:io';

import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/ads/interstitial_ad_cache.repository.dart';
import 'package:app/repositories/concluir_aulas.repository.dart';
import 'package:app/repositories/detalhes_aula.repository.dart';
import 'package:app/repositories/registro_visualizacao_aula.repository.dart';
import 'package:app/widgets/player/player.widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AssistirAulaPage extends StatefulWidget {
  final String idAula;

  const AssistirAulaPage({super.key, required this.idAula});

  @override
  State<AssistirAulaPage> createState() => _AssistirAulaPageState();
}

class _AssistirAulaPageState extends State<AssistirAulaPage> {
  late Future<DetalhesAula?> _futureDetalhesAula;

  @override
  void initState() {
    super.initState();
    // Força orientação horizontal
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // Esconde status bar e barra de navegação
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _futureDetalhesAula = DetalhesAulaRepository.instance.buscar(widget.idAula);
    RegistroVisualizacaoAulaRepository.instance.registrar(widget.idAula);
  }

  @override
  void dispose() {
    // Restaura orientação padrão
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // Restaura UI padrão (mostra status/navigation bar)
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: _futureDetalhesAula,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.hasData) {
              return _buildPlayer(snapshot.data!);
            } else {
              return _buildNaoFoiPossivelCarregarInformacoes();
            }
          }

          return _buildLoading();
        },
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildNaoFoiPossivelCarregarInformacoes() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          const Text(
            "Não foi possível carregar as informações.",
            style: TextStyle(fontSize: 18, color: Colors.red),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _futureDetalhesAula = DetalhesAulaRepository.instance.buscar(
                  widget.idAula,
                );
              });
            },
            child: const Text("Tentar Novamente"),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayer(DetalhesAula detalhes) {
    return _LayoutPlayer(detalhesAula: detalhes);
  }
}

class _LayoutPlayer extends StatefulWidget {
  final DetalhesAula detalhesAula;

  const _LayoutPlayer({super.key, required this.detalhesAula});

  @override
  State<_LayoutPlayer> createState() => _LayoutPlayerState();
}

class _LayoutPlayerState extends State<_LayoutPlayer> {
  final PlayerWidgetController _controller = PlayerWidgetController();
  bool _isPaused = false;
  bool _showBackButton = false;

  @override
  void initState() {
    super.initState();
    _aplicarOrientacaoHorizontal();
  }

  Future<void> _aplicarOrientacaoHorizontal() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _restaurarOrientacaoVertical() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void _onPause() {
    if (Platform.isIOS) {
      setState(() {
        _isPaused = true;
        _showBackButton = true;
      });
    }
  }

  void _onPlay() {
    if (Platform.isIOS) {
      setState(() {
        _isPaused = false;
        _showBackButton = false;
      });
    }
  }

  void _onBackPressed() async {
    await _restaurarOrientacaoVertical();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        children: [
          // Player de vídeo
          PlayerWidget(
            videoUrl: widget.detalhesAula.urlVideo,
            controller: _controller,
            onPlay: _onPlay,
            onPause: _onPause,
            onFinish: () async {
              await _restaurarOrientacaoVertical();
              ConcluirAulasRepository.instance.marcarComoConcluida(
                widget.detalhesAula.id,
                true,
              );
              if (AdsRepository.instance.canShowAds()) {
                InterstitialAdCacheRepository.instance.showInterstitial();
              }
              Navigator.pop(context);
            },
          ),
          // Botão de voltar (apenas iOS quando pausado)
          if (Platform.isIOS && _showBackButton)
            Positioned(
              top: 20,
              left: 20,
              child: SafeArea(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed: _onBackPressed,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
