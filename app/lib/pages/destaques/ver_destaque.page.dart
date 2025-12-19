import 'package:app/dialogs/processando.dialog.dart';
import 'package:app/extensions/duration.extension.dart';
import 'package:app/helpers/aulas/abrir_assistir_aula.helper.dart';
import 'package:app/helpers/avaliar_app/avaliar_app.helper.dart';
import 'package:app/helpers/resultado_pesquisa/abrir_resultado_pesquisa.helper.dart';
import 'package:app/helpers/ver_curso/abrir_ver_curso.helper.dart';
import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/assinatura/assinatura.repository.dart';
import 'package:app/repositories/curso_usuario.repository.dart';
import 'package:app/repositories/detalhes_aula.repository.dart';
import 'package:app/widgets/ads/cv_anchored_ad.widget.dart';
import 'package:app/widgets/icones/icone_favorito.widget.dart';
import 'package:app/widgets/icones/reacao_aula.widget.dart';
import 'package:app/widgets/imagem_privada.widget.dart';
import 'package:flutter/material.dart';

class VerDestaquePage extends StatefulWidget {
  final String idAula;

  const VerDestaquePage({super.key, required this.idAula});

  @override
  State<VerDestaquePage> createState() => _VerDestaquePageState();
}

class _VerDestaquePageState extends State<VerDestaquePage> {
  late Future<DetalhesAula?> _futureDetalhes;

  @override
  void initState() {
    super.initState();

    AvaliarAppHelper.instance.requestReview();

    _futureDetalhes = DetalhesAulaRepository.instance.buscar(widget.idAula);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: FutureBuilder(
          future: _futureDetalhes,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasData) {
                return _buildDetalhesAula(snapshot.data!);
              } else {
                return _buildNaoFoiPossivelCarregarInformacoes();
              }
            }

            return _buildLoading();
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (AdsRepository.instance.canShowAds()) BjjAnchoredAdWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildDetalhesAula(DetalhesAula detalhes) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            // Para manter 16:9, podemos usar AspectRatio
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ImagemPrivadaWidget(
                  url: detalhes.urlImagemCapa,
                  boxFit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    detalhes.nome,
                    textAlign: TextAlign.start,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ReacaoAulaWidget(
                  idAula: widget.idAula,
                  reacaoInicial: detalhes.reacao,
                  reload: false,
                ),
                IconeFavoritoWidget(
                  idAula: widget.idAula,
                  favorito: detalhes.favorita,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    detalhes.descricao,
                    textAlign: TextAlign.start,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            Column(
              children: [
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Duração: ${detalhes.duracao.descricao}",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (detalhes.concluida)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: Colors.green,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            "Você concluiu esta aula",
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (detalhes.categorias.isNotEmpty)
              Column(
                children: [
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Categorias",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Wrap com chips de pesquisa
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8.0,
                          runSpacing: 4.0,
                          alignment: WrapAlignment.start,
                          children:
                              detalhes.categorias
                                  .map(
                                    (item) => ChipCategoria(label: item.nome),
                                  )
                                  .toList(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            Column(
              children: [
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Esta aula faz parte do curso: ${detalhes.curso.nome}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildBotaoAssistirAulaAvulsa(detalhes)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "ou",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFCCCCCC),
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _buildAssistirCursoCompleto(detalhes)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildBotaoAssistirAulaAvulsa(DetalhesAula detalhes) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
        padding: const EdgeInsets.symmetric(vertical: 20.0),
      ),
      onPressed: () async {
        await _assistirAulaAvulsa(detalhes);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Assistir aula avulsa", style: TextStyle(fontSize: 18)),
          if (!AssinaturaRepository.instance.assinaturaAtiva)
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Icon(Icons.movie, color: Colors.white),
            ),
        ],
      ),
    );
  }

  Future<void> _assistirAulaAvulsa(DetalhesAula detalhes) async {
    await AbrirAssistirAulaHelper.of(this).abrir(idAula: detalhes.id);
  }

  Widget _buildAssistirCursoCompleto(DetalhesAula detalhes) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
        padding: const EdgeInsets.symmetric(vertical: 20.0),
      ),
      onPressed: () async {
        await _assistirCursoCompleto(detalhes);
      },
      child: const Text(
        "Assistir o curso completo",
        style: TextStyle(fontSize: 18),
      ),
    );
  }

  Future<void> _assistirCursoCompleto(DetalhesAula detalhes) async {
    final dialog = ProcessandoDialog.basico(
      state: this,
      textoTitulo: "Preparando o conteúdo...",
    );
    dialog.show();
    await CursoUsuarioRepository.instance.matricularUsuarioCurso(
      detalhes.curso.id,
    );
    if (mounted) {
      dialog.hide();
    }
    await AbrirVerCursoHelper.of(this).abrir(detalhes.curso.id);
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
                _futureDetalhes = DetalhesAulaRepository.instance.buscar(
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
}

class ChipCategoria extends StatefulWidget {
  final String label;

  const ChipCategoria({super.key, required this.label});

  @override
  State<ChipCategoria> createState() => _ChipCategoriaState();
}

class _ChipCategoriaState extends State<ChipCategoria> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AbrirResultadoPesquisaHelper.of(this).abrir(termo: widget.label);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Color(0xFF444444),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(widget.label),
      ),
    );
  }
}
