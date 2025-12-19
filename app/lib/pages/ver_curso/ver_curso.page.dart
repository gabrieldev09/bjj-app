import 'package:app/extensions/duration.extension.dart';
import 'package:app/helpers/aulas/abrir_assistir_aula.helper.dart';
import 'package:app/helpers/avaliar_app/avaliar_app.helper.dart';
import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/assinatura/assinatura.repository.dart';
import 'package:app/repositories/curso_usuario.repository.dart';
import 'package:app/widgets/ads/cv_anchored_ad.widget.dart';
import 'package:app/widgets/icones/icone_concluir_aula.widget.dart';
import 'package:app/widgets/icones/icone_favorito.widget.dart';
import 'package:app/widgets/icones/reacao_aula.widget.dart';
import 'package:app/widgets/imagem_privada.widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';

class VerCursoPage extends StatefulWidget {
  final String idCurso;

  const VerCursoPage({Key? key, required this.idCurso}) : super(key: key);

  @override
  State<VerCursoPage> createState() => _VerCursoPageState();
}

class _VerCursoPageState extends State<VerCursoPage> {
  late Future<CursoUsuario?> _futureCurso;

  @override
  void initState() {
    super.initState();

    AvaliarAppHelper.instance.requestReview();

    _futureCurso = CursoUsuarioRepository.instance.buscar(widget.idCurso);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _futureCurso,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasData) {
            return _Layout(cursoUsuario: snapshot.data!);
          } else {
            return _buildNaoFoiPossivelCarregarInformacoes();
          }
        }

        return _buildLoading();
      },
    );
  }

  Widget _buildNaoFoiPossivelCarregarInformacoes() {
    return Scaffold(
      body: Center(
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
                  _futureCurso = CursoUsuarioRepository.instance.buscar(
                    widget.idCurso,
                  );
                });
              },
              child: const Text("Tentar Novamente"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Carregando Curso..."),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _Layout extends StatefulWidget {
  final CursoUsuario cursoUsuario;

  const _Layout({super.key, required this.cursoUsuario});

  @override
  State<_Layout> createState() => _LayoutState();
}

class _LayoutState extends State<_Layout> {
  Aula? _aulaAual;
  bool _arquivado = false;

  @override
  void initState() {
    super.initState();
    _arquivado = widget.cursoUsuario.arquivado;
    _aulaAual =
        widget.cursoUsuario.modulos.isNotEmpty
            ? widget.cursoUsuario.modulos[0].aulas.first
            : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cursoUsuario.nome),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_arquivado ? Icons.unarchive : Icons.archive),
            onPressed: () {
              setState(() {
                _arquivado = !_arquivado;
                CursoUsuarioRepository.instance.arquivarCurso(
                  widget.cursoUsuario.id,
                  _arquivado,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      _arquivado
                          ? "Curso arquivado com sucesso!"
                          : "Curso desarquivado com sucesso!",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFFCCCCCC),
                      ),
                    ),
                    backgroundColor: const Color(0xFF222222),
                  ),
                );
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Column(
                children: [
                  _buildImagemCapaAulaSelecionada(),
                  if (_aulaAual != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            "Aula ${_aulaAual!.ordem}: ${_aulaAual!.nome}",
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        ReacaoAulaWidget(idAula: _aulaAual!.id, reload: true),
                        IconeFavoritoWidget(
                          idAula: _aulaAual!.id,
                          favorito: _aulaAual!.favorita,
                          reload: false,
                        ),
                      ],
                    ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _aulaAual!.descricao,
                          textAlign: TextAlign.start,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(child: _buildListaSecoes()),
            if (AdsRepository.instance.canShowAds()) BjjAnchoredAdWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildImagemCapaAulaSelecionada() {
    final url = _aulaAual?.urlImagemCapa ?? widget.cursoUsuario.urlImagemCapa;

    return GestureDetector(
      onTap: () async {
        final aula = _aulaAual;

        if (aula == null) return;

        await AbrirAssistirAulaHelper.of(this).abrir(idAula: aula.id);
      },
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ImagemPrivadaWidget(url: url, boxFit: BoxFit.cover),
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_circle_fill,
                    size: 64,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lista das seções usando SliverStickyHeader para cada seção
  Widget _buildListaSecoes() {
    return CustomScrollView(
      slivers: [
        for (int i = 0; i < widget.cursoUsuario.modulos.length; i++)
          SliverStickyHeader(
            /// Cabeçalho que fica “grudado” (sticky) no topo
            header: _buildSecaoHeader(widget.cursoUsuario.modulos[i].nome),

            /// Sliver que contém a lista de aulas dessa seção
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, indexAula) {
                final aula = widget.cursoUsuario.modulos[i].aulas[indexAula];
                return _buildAulaItem(aula);
              }, childCount: widget.cursoUsuario.modulos[i].aulas.length),
            ),
          ),
      ],
    );
  }

  /// Constrói o header (título do módulo + botão de concluir)
  Widget _buildSecaoHeader(String titulo) {
    return Container(
      height: 30,
      color: Color(0xFF333333),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  /// Constrói o layout de cada aula
  Widget _buildAulaItem(Aula aula) {
    final bool isCurrentPlaying = (aula.id == _aulaAual?.id);

    return InkWell(
      onTap: () {
        setState(() {
          _aulaAual = aula;
        });
      },
      onDoubleTap: () async {
        setState(() {
          _aulaAual = aula;
        });
        await AbrirAssistirAulaHelper.of(this).abrir(idAula: aula.id);
      },
      child: Container(
        color:
            isCurrentPlaying
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.transparent,
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 100,
                  height: 75,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: ImagemPrivadaWidget(
                      url: aula.urlImagemCapa,
                      boxFit: BoxFit.cover,
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Aula ${aula.ordem}: ${aula.nome}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Duração: ${aula.duracao.descricao}'),
                                if (!AssinaturaRepository
                                    .instance
                                    .assinaturaAtiva)
                                  Text(
                                    'Assistir grátis depois de um anúncio',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconeFavoritoWidget(
                            idAula: aula.id,
                            favorito: aula.favorita,
                          ),
                          IconeConcluirAulaWidget(
                            idAula: aula.id,
                            concluida: aula.concluida,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
