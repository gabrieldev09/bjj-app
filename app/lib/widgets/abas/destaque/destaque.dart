import 'dart:io';

import 'package:app/auth/auth.dart';
import 'package:app/dialogs/processando.dialog.dart';
import 'package:app/helpers/conta/abrir_conta.helper.dart';
import 'package:app/helpers/destaques/abrir_ver_destaque.helper.dart';
import 'package:app/helpers/login/abrir_login.helper.dart';
import 'package:app/helpers/ver_curso/abrir_ver_curso.helper.dart';
import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/assinatura/assinatura.repository.dart';
import 'package:app/repositories/curso_usuario.repository.dart';
import 'package:app/repositories/destaques.repository.dart';
import 'package:app/widgets/ads/cv_inline_ad.widget.dart';
import 'package:app/widgets/card/card.widget.dart';
import 'package:app/widgets/card_oferta_fixa.widget.dart';
import 'package:app/widgets/imagem_privada.widget.dart';
import 'package:dots_indicator/dots_indicator.dart'
    show DotsDecorator, DotsIndicator;
import 'package:flutter/material.dart';

class DestaquesTab extends StatefulWidget {
  const DestaquesTab({super.key});

  @override
  State<DestaquesTab> createState() => _DestaquesTabState();
}

class _DestaquesTabState extends State<DestaquesTab> {
  var _currentPage = 0.0;

  late Future<Destaques?> _future;

  @override
  void initState() {
    super.initState();
    _future = DestaquesRepository.instance.buscar();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasData) {
            return _buildLayout(snapshot.data!);
          } else {
            return _buildNaoFoiPossivelCarregarInformacoes();
          }
        }

        return _buildLoading();
      },
    );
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
                _future = DestaquesRepository.instance.buscar();
              });
            },
            child: const Text("Tentar Novamente"),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return Center(child: CircularProgressIndicator());
  }

  Widget _buildLayout(Destaques destaques) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildWelcomeSection(),
          const SizedBox(height: 8),
          _buildHighlightPageView(destaques.slider),
          Row(
            children: [
              Expanded(
                child: DotsIndicator(
                  dotsCount: destaques.slider.destaques.length,
                  position: _currentPage,
                  decorator: const DotsDecorator(color: Colors.grey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!AssinaturaRepository.instance.assinaturaAtiva &&
              Platform.isAndroid)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CardOfertaFixaWidget(),
            ),
          for (var categoria in destaques.grid.categorias)
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: _buildCategorySection(
                    title: "Top ${categoria.aulas.length} ${categoria.nome}",
                    items:
                        categoria.aulas
                            .map(
                              (e) => {
                                "title": e.titulo,
                                "image": e.urlImagemCapa,
                                "idAula": e.idAula,
                              },
                            )
                            .toList(),
                  ),
                ),

                if (AdsRepository.instance.canShowAds())
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: BjjInlineAdWidget(),
                  ),
              ],
            ),

          Text(
            "Cursos",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (var curso in destaques.cursos) _CursoListItem(curso: curso),
        ],
      ),
    );
  }

  /// 1. Seção de boas-vindas
  Widget _buildWelcomeSection() {
    if (Auth.instance.isAnonymous() && Platform.isAndroid) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              "Novidades",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(
            onPressed: () async {
              await AbrirLoginHelper.of(
                this,
              ).abrir(limparPilhaNavegacao: false);
            },
            child: const Text(
              "Fazer Login",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            onPressed: () async {
              await AbrirContaHelper.of(this).abrir();
            },
            icon: Icon(Icons.settings, color: Theme.of(context).primaryColor),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            "Destaques",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(
          onPressed: () async {
            await AbrirContaHelper.of(this).abrir();
          },
          icon: Icon(Icons.settings, color: Theme.of(context).primaryColor),
        ),
      ],
    );
  }

  /// 2. PageView de destaques
  Widget _buildHighlightPageView(DestaquesSlider slider) {
    return SizedBox(
      height:
          320, // Altura aproximada para manter o aspecto 16:9 e acomodar textos
      child: PageView(
        onPageChanged: (int page) {
          setState(() {
            _currentPage = page.toDouble();
          });
        },
        children: [
          for (var slide in slider.destaques)
            HighlightItem(
              idAula: slide.idAula,
              imageUrl: slide.urlImagemCapa,
              title: slide.titulo,
              description: slide.descricao,
            ),
        ],
      ),
    );
  }

  /// 3. Seção para categorias com grid
  Widget _buildCategorySection({
    required String title,
    required List<Map<String, String>> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        // Grid com dois itens por linha
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // 2 itens por linha
            crossAxisSpacing: 8.0, // Espaçamento horizontal entre os itens
            mainAxisSpacing: 8.0, // Espaçamento vertical entre os itens
            childAspectRatio: 1.0, // Ajuste para aproximar do quadrado
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return GridHighlightItem(
              idAula: item["idAula"] ?? "",
              title: item["title"] ?? "Título desconhecido",
              imageUrl: item["image"] ?? "",
            );
          },
        ),
      ],
    );
  }
}

/// Widget reutilizável para cada item de destaque no PageView

class HighlightItem extends StatefulWidget {
  final String idAula;
  final String imageUrl;
  final String title;
  final String description;

  const HighlightItem({
    Key? key,
    required this.idAula,
    required this.imageUrl,
    required this.title,
    required this.description,
  }) : super(key: key);

  @override
  State<HighlightItem> createState() => _HighlightItemState();
}

class _HighlightItemState extends State<HighlightItem> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await AbrirVerDestaqueHelper.of(this).abrir(idAula: widget.idAula);
      },
      child: Column(
        children: [
          // Para manter 16:9, podemos usar AspectRatio
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ImagemPrivadaWidget(
                url: widget.imageUrl,
                boxFit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.description,
                  textAlign: TextAlign.start,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Widget reutilizável para cada item da grade

class GridHighlightItem extends StatefulWidget {
  final String idAula;
  final String title;
  final String imageUrl;

  const GridHighlightItem({
    Key? key,
    required this.idAula,
    required this.title,
    required this.imageUrl,
  }) : super(key: key);

  @override
  State<GridHighlightItem> createState() => _GridHighlightItemState();
}

class _GridHighlightItemState extends State<GridHighlightItem> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await AbrirVerDestaqueHelper.of(this).abrir(idAula: widget.idAula);
      },
      child: Column(
        children: [
          Expanded(
            // Para exibir a imagem na maior área do item
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ImagemPrivadaWidget(
                url: widget.imageUrl,
                boxFit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CursoListItem extends StatefulWidget {
  final Curso curso;

  const _CursoListItem({super.key, required this.curso});

  @override
  State<_CursoListItem> createState() => _CursoListItemState();
}

class _CursoListItemState extends State<_CursoListItem> {
  @override
  Widget build(BuildContext context) {
    return CardWidget(
      cor: Colors.transparent,
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ImagemPrivadaWidget(
                      url: widget.curso.urlImagemCapa,
                      height: 250,
                      boxFit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                // Coluna com Nome, Número de aulas e Progresso
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.curso.nome,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.curso.descricao,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (!widget.curso.matriculado)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await _matricularNoCursoEAbrir();
                      },
                      child: const Text("Fazer este curso"),
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await _abrirCurso();
                      },
                      child: const Text("Abrir curso"),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _matricularNoCursoEAbrir() async {
    final dialog = ProcessandoDialog.basico(
      state: this,
      textoTitulo: "Preparando o conteúdo...",
    );
    dialog.show();
    await CursoUsuarioRepository.instance.matricularUsuarioCurso(
      widget.curso.id,
    );
    dialog.hide();

    await _abrirCurso();
  }

  Future<void> _abrirCurso() async {
    await AbrirVerCursoHelper.of(this).abrir(widget.curso.id);
  }
}
