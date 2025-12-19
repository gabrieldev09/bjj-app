import 'package:app/extensions/duration.extension.dart';
import 'package:app/helpers/destaques/abrir_ver_destaque.helper.dart';
import 'package:app/helpers/resultado_pesquisa/abrir_resultado_pesquisa.helper.dart';
import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/pesquisa.repository.dart';
import 'package:app/widgets/ads/cv_anchored_ad.widget.dart';
import 'package:app/widgets/imagem_privada.widget.dart';
import 'package:flutter/material.dart';

class ResultadoPesquisaPage extends StatefulWidget {
  final String termo;

  const ResultadoPesquisaPage({super.key, required this.termo});

  @override
  State<ResultadoPesquisaPage> createState() => _ResultadoPesquisaPageState();
}

class _ResultadoPesquisaPageState extends State<ResultadoPesquisaPage> {
  late Future<ResultadoPesquisa> _futureResultadoPesquisa;

  @override
  void initState() {
    super.initState();
    _futureResultadoPesquisa = PesquisaRepository.instance.pesquisar(
      widget.termo,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.termo)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: FutureBuilder(
                future: _futureResultadoPesquisa,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    if (snapshot.hasData) {
                      return _buildResultadoPesquisa(snapshot.requireData);
                    } else {
                      return _buildNenhumResultadoEncontrado();
                    }
                  }

                  return _buildLoading();
                },
              ),
            ),
            if (AdsRepository.instance.canShowAds()) BjjAnchoredAdWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(child: CircularProgressIndicator());
  }

  Widget _buildResultadoPesquisa(ResultadoPesquisa resultado) {
    if (resultado.aulas.isEmpty) {
      return _buildNenhumResultadoEncontrado();
    }

    return ListView.separated(
      itemBuilder: (context, index) {
        return Item(aula: resultado.aulas[index]);
      },
      separatorBuilder: (context, index) {
        if (index == 0) {
          return SizedBox.shrink();
        }

        return SizedBox(height: 8);
      },
      itemCount: resultado.aulas.length,
      padding: EdgeInsets.symmetric(horizontal: 10),
    );
  }

  Widget _buildNenhumResultadoEncontrado() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 75, color: Color(0xFFCCCCCC)),
          const SizedBox(height: 10),
          Text(
            'Nenhum resultado encontrado para "${widget.termo}".',
            style: TextStyle(fontSize: 18, color: Color(0xFFCCCCCC)),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await AbrirResultadoPesquisaHelper.of(
                        this,
                      ).abrir(termo: "");
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search),
                        const SizedBox(width: 10),
                        const Text("Encontrar Vídeos e Cursos"),
                      ],
                    ),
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

class Item extends StatefulWidget {
  final Aula aula;

  const Item({Key? key, required this.aula}) : super(key: key);

  @override
  State<Item> createState() => _ItemState();
}

class _ItemState extends State<Item> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        PesquisaRepository.instance.registrarAcessoAulaPesquisa(
          aula: widget.aula,
        );
        await AbrirVerDestaqueHelper.of(this).abrir(idAula: widget.aula.id);
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              // Imagem à esquerda
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ImagemPrivadaWidget(
                  url: widget.aula.urlImagem,
                  height: 60,
                  width: 60,
                  boxFit: BoxFit.cover,
                ),
              ),

              const SizedBox(width: 12),

              // Coluna com informações (nome, duração, barra de progresso)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.aula.nome,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text('Duração: ${widget.aula.duracao.descricao}'),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
