import 'package:admin/models/aula.model.dart';
import 'package:admin/models/curso.model.dart';
import 'package:admin/models/modulo.model.dart';
import 'package:admin/repositories/curso.repository.dart';
import 'package:flutter/material.dart';

import 'aula_form_dialog.dart';
import 'curso_form_dialog.dart';
import 'modulo_form_dialog.dart';

class CursosWidget extends StatefulWidget {
  const CursosWidget({super.key});

  @override
  State<CursosWidget> createState() => _CursosWidgetState();
}

class _CursosWidgetState extends State<CursosWidget> {
  late CursoRepository _repo;
  List<CursoModel> _cursos = [];

  final Set<String> _expandedCursos = {}; // curso.id
  final Set<String> _expandedModulos = {}; // "$cursoId|$moduloId"

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _repo = CursoRepository.of(context);
    _loadData();
  }

  Future<void> _loadData() async {
    await _repo.carregar();
    setState(() => _cursos = _repo.cursos);
  }

  /* ───────── helper de loading global ───────── */
  Future<void> _withLoading(Future<void> Function() action) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      await action();
    } finally {
      if (mounted) Navigator.pop(context); // fecha progress
    }
  }

  void _showSuccess(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  /* ═════════════ CURSO ═════════════ */

  Future<void> _openCursoForm({CursoModel? curso}) async {
    final result = await showDialog<CursoModel>(
      context: context,
      builder: (_) => CursoFormDialog(curso: curso),
    );
    if (result != null) {
      final isEdit = curso != null;
      await _withLoading(() async {
        await _repo.salvar(result);
        await _loadData();
      });
      _showSuccess(isEdit ? 'Curso atualizado!' : 'Curso criado!');
    }
  }

  /* ═════════════ MÓDULO ═════════════ */

  Future<void> _openModuloForm(CursoModel curso, {ModuloModel? modulo}) async {
    final result = await showDialog<ModuloModel>(
      context: context,
      builder: (_) => ModuloFormDialog(modulo: modulo),
    );
    if (result != null) {
      final isEdit = modulo != null;
      await _withLoading(() async {
        await _saveModulo(curso, result);
        await _loadData();
      });
      _showSuccess(isEdit ? 'Módulo atualizado!' : 'Módulo criado!');
    }
  }

  Future<void> _saveModulo(CursoModel curso, ModuloModel modulo) async {
    final modulos = [...curso.modulos];
    final idx = modulos.indexWhere((m) => m.id == modulo.id);
    if (idx >= 0) {
      modulos[idx] = modulo;
    } else {
      modulos.add(modulo);
    }
    await _repo.salvar(curso.copyWith(modulos: modulos));
  }

  /* ═════════════ AULA ═════════════ */

  Future<void> _openAulaForm(
    CursoModel curso,
    ModuloModel modulo, {
    AulaModel? aula,
  }) async {
    final result = await showDialog<AulaModel>(
      context: context,
      builder: (_) => AulaFormDialog(aula: aula),
    );
    if (result != null) {
      final isEdit = aula != null;
      await _withLoading(() async {
        await _saveAula(curso, modulo, result);
        await _loadData();
      });
      _showSuccess(isEdit ? 'Aula atualizada!' : 'Aula criada!');
    }
  }

  Future<void> _saveAula(
    CursoModel curso,
    ModuloModel modulo,
    AulaModel aula,
  ) async {
    final aulas = [...modulo.aulas];
    final idx = aulas.indexWhere((a) => a.id == aula.id);
    if (idx >= 0) {
      aulas[idx] = aula;
    } else {
      aulas.add(aula);
    }
    await _saveModulo(curso, modulo.copyWith(aulas: aulas));
  }

  /* ═════════════ UI ═════════════ */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cursos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openCursoForm(),
        child: const Icon(Icons.add),
      ),
      body:
          _cursos.isEmpty
              ? const Center(child: Text('Nenhum curso cadastrado.'))
              : ListView.builder(
                itemCount: _cursos.length,
                itemBuilder: (_, i) => _buildCursoCard(_cursos[i]),
              ),
    );
  }

  /* ------------------- Curso ------------------- */

  Widget _buildCursoCard(CursoModel curso) {
    final isOpen = _expandedCursos.contains(curso.id);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: _thumb(curso.urlImagemCapa),
            title: Text(
              "${curso.nome}${curso.habilitado ? '' : ' (desabilitado)'}",
            ),
            subtitle: Text(
              curso.descricao,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Wrap(
              spacing: 4,
              children: [
                TextButton(
                  onPressed:
                      () => setState(
                        () =>
                            isOpen
                                ? _expandedCursos.remove(curso.id)
                                : _expandedCursos.add(curso.id),
                      ),
                  child: Text(isOpen ? 'Ocultar módulos' : 'Ver módulos'),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _openCursoForm(curso: curso),
                ),
              ],
            ),
          ),
          if (isOpen) _buildListaModulos(curso),
        ],
      ),
    );
  }

  /* ------------------- Módulos ------------------- */

  Widget _buildListaModulos(CursoModel curso) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 12, right: 12),
      child: Column(
        children: [
          for (final modulo in curso.modulos) _buildModuloTile(curso, modulo),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _openModuloForm(curso),
              icon: const Icon(Icons.add),
              label: const Text('Novo módulo'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuloTile(CursoModel curso, ModuloModel modulo) {
    final key = '${curso.id}|${modulo.id}';
    final isOpen = _expandedModulos.contains(key);

    return Column(
      children: [
        ListTile(
          leading: _thumb(modulo.urlImagemCapa, fallback: Icons.menu_book),
          title: Text(
            "${modulo.nome}${modulo.habilitado ? '' : ' (desabilitado)'}",
          ),
          subtitle: Text(
            modulo.descricao,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Wrap(
            spacing: 4,
            children: [
              TextButton(
                onPressed:
                    () => setState(
                      () =>
                          isOpen
                              ? _expandedModulos.remove(key)
                              : _expandedModulos.add(key),
                    ),
                child: Text(isOpen ? 'Ocultar aulas' : 'Ver aulas'),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _openModuloForm(curso, modulo: modulo),
              ),
            ],
          ),
        ),
        if (isOpen) _buildListaAulas(curso, modulo),
      ],
    );
  }

  /* ------------------- Aulas ------------------- */

  Widget _buildListaAulas(CursoModel curso, ModuloModel modulo) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 12, bottom: 8),
      child: Column(
        children: [
          for (final aula in modulo.aulas)
            ListTile(
              leading: _thumb(
                aula.urlImagemCapa,
                fallback: Icons.play_circle_fill,
              ),
              title: Text(
                "${aula.nome}${aula.habilitado ? '' : ' (desabilitada)'}",
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Duração: ${aula.duracao.inSeconds} s',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final cat in aula.categorias)
                        Chip(
                          label: Text(
                            cat.nome,
                            style: const TextStyle(fontSize: 12),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _openAulaForm(curso, modulo, aula: aula),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _openAulaForm(curso, modulo),
              icon: const Icon(Icons.add),
              label: const Text('Nova aula'),
            ),
          ),
        ],
      ),
    );
  }

  /* ------------------- Util ------------------- */

  Widget _thumb(String url, {IconData fallback = Icons.image_not_supported}) {
    return url.isNotEmpty
        ? Image.network(url, width: 48, height: 48, fit: BoxFit.cover)
        : Icon(fallback, size: 40);
  }
}
