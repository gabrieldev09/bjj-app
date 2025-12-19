import 'package:app/dialogs/processando.dialog.dart';
import 'package:app/helpers/ver_curso/abrir_ver_curso.helper.dart';
import 'package:app/repositories/curso_usuario.repository.dart';
import 'package:app/repositories/cursos.repository.dart';
import 'package:app/widgets/card/card.widget.dart';
import 'package:app/widgets/imagem_privada.widget.dart';
import 'package:flutter/material.dart';

class CursosTab extends StatefulWidget {
  const CursosTab({super.key});

  @override
  State<CursosTab> createState() => _CursosTabState();
}

class _CursosTabState extends State<CursosTab> {
  late Future<Resultado?> _future;

  @override
  void initState() {
    super.initState();
    _future = CursosRepository.instance.buscar();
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
                _future = CursosRepository.instance.buscar();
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

  Widget _buildLayout(Resultado resultado) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Cursos",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (var curso in resultado.cursos) _CursoListItem(curso: curso),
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
