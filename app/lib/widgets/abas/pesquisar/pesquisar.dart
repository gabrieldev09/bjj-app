import 'package:app/helpers/avaliar_app/avaliar_app.helper.dart';
import 'package:app/helpers/resultado_pesquisa/abrir_resultado_pesquisa.helper.dart';
import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/pesquisa.repository.dart';
import 'package:app/widgets/ads/cv_inline_ad.widget.dart';
import 'package:flutter/material.dart';

class PesquisarTab extends StatefulWidget {
  const PesquisarTab({super.key});

  @override
  State<PesquisarTab> createState() => _PesquisarTabState();
}

class _PesquisarTabState extends State<PesquisarTab> {
  late Future<SugestoesPesquisa?> _futureSugestoes;

  @override
  void initState() {
    super.initState();

    AvaliarAppHelper.instance.requestReview();

    _futureSugestoes = PesquisaRepository.instance.buscarSugestoesPesquisa();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesquisar'), centerTitle: true),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Campo de Pesquisa
              CampoPesquisa(),

              const SizedBox(height: 24),

              FutureBuilder(
                future: _futureSugestoes,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    if (snapshot.hasData) {
                      final sugestoes = snapshot.data!;
                      return _buildSugestoesPesquisa(sugestoes);
                    }
                  }

                  return SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSugestoesPesquisa(SugestoesPesquisa sugestoes) {
    return Column(
      children: [
        // Título da seção "Principais Pesquisas"
        if (sugestoes.principaisPesquisas.pesquisas.isNotEmpty)
          Column(
            children: [
              TituloSecao(titulo: 'Principais Pesquisas'),
              const SizedBox(height: 8),
              // Wrap com chips de pesquisa
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children:
                    sugestoes.principaisPesquisas.pesquisas
                        .map((item) => ChipPesquisa(label: item.termo))
                        .toList(),
              ),
              const SizedBox(height: 24),
            ],
          ),

        if (AdsRepository.instance.canShowAds())
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BjjInlineAdWidget(),
          ),

        // Título da seção "Procurar Categorias"
        TituloSecao(titulo: 'Procurar Categorias'),
        const SizedBox(height: 8),

        // Lista de categorias
        ListaCategorias(
          categorias:
              sugestoes.principaisCategorias.categorias
                  .map((e) => e.nome)
                  .toList(),
        ),
      ],
    );
  }
}

/// Widget reutilizável para o campo de pesquisa.
/// Exibe um [TextField] com um ícone de lupa dentro do campo.

class CampoPesquisa extends StatefulWidget {
  const CampoPesquisa({super.key});

  @override
  State<CampoPesquisa> createState() => _CampoPesquisaState();
}

class _CampoPesquisaState extends State<CampoPesquisa> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Pesquise um tema...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
      ),
      onSubmitted: (String value) {
        AbrirResultadoPesquisaHelper.of(this).abrir(termo: value);
      },
    );
  }
}

/// Widget para exibir um título de seção.
class TituloSecao extends StatelessWidget {
  final String titulo;

  const TituloSecao({Key? key, required this.titulo}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      titulo,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }
}

/// Widget que representa um "chip" de pesquisa.
class ChipPesquisa extends StatefulWidget {
  final String label;

  const ChipPesquisa({super.key, required this.label});

  @override
  State<ChipPesquisa> createState() => _ChipPesquisaState();
}

class _ChipPesquisaState extends State<ChipPesquisa> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AbrirResultadoPesquisaHelper.of(this).abrir(termo: widget.label);
      },
      child: Chip(label: Text(widget.label)),
    );
  }
}

/// Widget que exibe a lista de categorias com um ícone de lupa à direita.

class ListaCategorias extends StatefulWidget {
  final List<String> categorias;

  const ListaCategorias({super.key, required this.categorias});

  @override
  State<ListaCategorias> createState() => _ListaCategoriasState();
}

class _ListaCategoriasState extends State<ListaCategorias> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children:
          widget.categorias.map((categoria) {
            return ListTile(
              title: Text(categoria),
              trailing: const Icon(Icons.search),
              onTap: () {
                AbrirResultadoPesquisaHelper.of(this).abrir(termo: categoria);
              },
            );
          }).toList(),
    );
  }
}
