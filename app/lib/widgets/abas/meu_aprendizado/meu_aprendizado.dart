import 'package:app/helpers/resultado_pesquisa/abrir_resultado_pesquisa.helper.dart';
import 'package:app/helpers/ver_curso/abrir_ver_curso.helper.dart';
import 'package:app/repositories/meu_aprendizado.repository.dart';
import 'package:app/widgets/imagem_privada.widget.dart';
import 'package:flutter/material.dart';

/// Enum para representar cada categoria de curso
enum CategoriaCurso { todos, baixados, arquivados }

/// Widget principal da aba "Meus estudos"
class MeuAprendizadoTab extends StatefulWidget {
  const MeuAprendizadoTab({Key? key}) : super(key: key);

  @override
  State<MeuAprendizadoTab> createState() => _MeuAprendizadoTabState();
}

class _MeuAprendizadoTabState extends State<MeuAprendizadoTab> {
  late Future<ResultadoConsulta?> _futureDados;

  /// Estado atual da categoria selecionada
  CategoriaCurso categoriaSelecionada = CategoriaCurso.todos;

  @override
  void initState() {
    super.initState();
    _futureDados = MeuAprendizadoRepository.instance.buscar();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Título
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Meus cursos',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),

        // Filtro de categorias
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildFiltroButton(
              context: context,
              label: 'Ativos',
              categoria: CategoriaCurso.todos,
            ),
            // const SizedBox(width: 8),
            // _buildFiltroButton(
            //   context: context,
            //   label: 'Baixados',
            //   categoria: CategoriaCurso.baixados,
            // ),
            const SizedBox(width: 8),
            _buildFiltroButton(
              context: context,
              label: 'Arquivados',
              categoria: CategoriaCurso.arquivados,
            ),
          ],
        ),

        Expanded(
          child: FutureBuilder(
            future: _futureDados,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.hasData) {
                  return _buildListaCursos(snapshot.data!);
                } else {
                  return _buildNenhumaInformacaoEncontrada();
                }
              }

              return _buildLoading();
            },
          ),
        ),
      ],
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
          Icon(
            Icons.movie_creation_outlined,
            size: 75,
            color: Color(0xFFCCCCCC),
          ),
          const SizedBox(height: 10),
          const Text(
            "Nenhum curso encontrado.",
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

  Widget _buildListaCursos(ResultadoConsulta resultado) {
    final categoria = categoriaSelecionada;
    List<Curso> cursosFiltrados;

    switch (categoria) {
      case CategoriaCurso.todos:
        cursosFiltrados =
            resultado.todos.where((curso) => !curso.arquivado).toList();
        break;
      case CategoriaCurso.baixados:
        cursosFiltrados = resultado.baixados;
        break;
      case CategoriaCurso.arquivados:
        cursosFiltrados = resultado.arquivados;
        break;
    }

    if (cursosFiltrados.isEmpty) {
      return _buildNenhumaInformacaoEncontrada();
    }

    return ListView.builder(
      itemCount: cursosFiltrados.length,
      itemBuilder: (context, index) {
        final curso = cursosFiltrados[index];
        return GestureDetector(
          child: _CursoListItem(curso: curso),
          onTap: () async {
            await _abrirCurso(curso);
          },
        );
      },
    );
  }

  Future<void> _abrirCurso(Curso curso) async {
    await AbrirVerCursoHelper.of(this).abrir(curso.id);

    if (!mounted) {
      return;
    }

    setState(() {
      categoriaSelecionada = CategoriaCurso.todos;
      _futureDados = MeuAprendizadoRepository.instance.buscar();
    });
  }

  /// Constrói o botão de filtro com aparência de botão arredondado,
  /// destacando o selecionado com a cor primária.
  Widget _buildFiltroButton({
    required BuildContext context,
    required String label,
    required CategoriaCurso categoria,
  }) {
    final bool isSelected = categoriaSelecionada == categoria;
    return InkWell(
      onTap: () {
        setState(() {
          categoriaSelecionada = categoria;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

/// Widget para exibir cada item de curso na lista
class _CursoListItem extends StatelessWidget {
  final Curso curso;

  const _CursoListItem({Key? key, required this.curso}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // Imagem do curso
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ImagemPrivadaWidget(
                url: curso.urlImagemCapa,
                width: 80,
                height: 80,
                boxFit: BoxFit.cover,
              ),
            ),

            const SizedBox(width: 12),

            // Coluna com Nome, Número de aulas e Progresso
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    curso.nome,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${curso.totalAulas} aulas',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: curso.progresso / 100.0),
                  const SizedBox(height: 4),
                  Text(
                    '${curso.progresso}% concluído',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
