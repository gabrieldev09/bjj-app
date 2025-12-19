import 'package:app/extensions/duration.extension.dart';
import 'package:app/helpers/resultado_pesquisa/abrir_resultado_pesquisa.helper.dart';
import 'package:app/repositories/favoritos.repository.dart';
import 'package:app/widgets/icones/icone_favorito.widget.dart';
import 'package:app/widgets/imagem_privada.widget.dart';
import 'package:flutter/material.dart';

class FavoritosTab extends StatefulWidget {
  const FavoritosTab({Key? key}) : super(key: key);

  @override
  _FavoritosTabState createState() => _FavoritosTabState();
}

class _FavoritosTabState extends State<FavoritosTab> {
  late Future<Resultado?> _futureDados;

  @override
  void initState() {
    super.initState();
    _futureDados = FavoritosRepository.instance.buscar();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _futureDados,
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
                _futureDados = FavoritosRepository.instance.buscar();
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

  Widget _buildNenhumaInformacaoEncontrada() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 75, color: Color(0xFFCCCCCC)),
          const SizedBox(height: 10),
          const Text(
            "Nenhum favorito encontrado.",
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

  Widget _buildLayout(Resultado resultado) {
    if (resultado.aulas.isEmpty) {
      return _buildNenhumaInformacaoEncontrada();
    }

    return ListView.builder(
      itemCount: resultado.aulas.length,
      itemBuilder: (context, index) {
        final aula = resultado.aulas[index];
        return Column(
          children: [
            if (index == 0)
              // Título
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Favoritos',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            AulaFavoritaItem(aula: aula),
          ],
        );
      },
    );
  }
}

// Widget que representa cada item da lista
class AulaFavoritaItem extends StatelessWidget {
  final Aula aula;

  const AulaFavoritaItem({Key? key, required this.aula}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            // Imagem à esquerda
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ImagemPrivadaWidget(
                url: aula.urlImagemCapa,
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
                    aula.nome,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('Duração: ${aula.duracao.descricao}'),
                  const SizedBox(height: 6),
                ],
              ),
            ),
            IconeFavoritoWidget(idAula: aula.id, favorito: true),
          ],
        ),
      ),
    );
  }
}
