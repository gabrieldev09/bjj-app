import 'package:admin/models/categoria.model.dart';
import 'package:admin/repositories/categoria.repository.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class CategoriasWidget extends StatefulWidget {
  const CategoriasWidget({super.key});

  @override
  State<CategoriasWidget> createState() => _CategoriasWidgetState();
}

class _CategoriasWidgetState extends State<CategoriasWidget> {
  late CategoriaRepository _repo;
  List<CategoriaModel> _categorias = [];

  /* ─────────── Ciclo de vida ─────────── */

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // obtém o repo já configurado com Dio + JWT
    _repo = CategoriaRepository.of(context);
    _loadData();
  }

  Future<void> _loadData() async {
    await _repo.carregar();
    if (mounted) setState(() => _categorias = _repo.categorias);
  }

  /* ──────────── CRUD ──────────── */

  Future<void> _openForm({CategoriaModel? categoria}) async {
    final result = await showDialog<CategoriaModel>(
      context: context,
      builder: (_) => _CategoriaFormDialog(categoria: categoria),
    );
    if (result != null) {
      await _repo.salvar(result);
      await _loadData(); // recarrega para refletir backend
    }
  }

  /* ──────────── UI ──────────── */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body:
          _categorias.isEmpty
              ? const Center(child: Text('Nenhuma categoria cadastrada.'))
              : ListView.builder(
                itemCount: _categorias.length,
                itemBuilder:
                    (_, i) => Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        title: Text(_categorias[i].nome),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _openForm(categoria: _categorias[i]),
                        ),
                      ),
                    ),
              ),
    );
  }
}

/* ═════════════ DIALOGO DE CATEGORIA ═════════════ */

class _CategoriaFormDialog extends StatefulWidget {
  final CategoriaModel? categoria;
  const _CategoriaFormDialog({this.categoria});

  @override
  State<_CategoriaFormDialog> createState() => _CategoriaFormDialogState();
}

class _CategoriaFormDialogState extends State<_CategoriaFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _idCtrl, _nomeCtrl;
  late final bool _isEditing;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.categoria != null;
    _idCtrl = TextEditingController(
      text: widget.categoria?.id ?? const Uuid().v4(),
    );
    _nomeCtrl = TextEditingController(text: widget.categoria?.nome ?? '');
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _nomeCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final categoria = CategoriaModel(
      id: _isEditing ? _idCtrl.text.trim() : '',
      nome: _nomeCtrl.text.trim(),
      habilitado: widget.categoria?.habilitado ?? true,
    );
    Navigator.pop(context, categoria);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Editar categoria' : 'Nova categoria'),
      content: Form(
        key: _formKey,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 350),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isEditing) // ID só quando editar
                TextFormField(
                  controller: _idCtrl,
                  decoration: const InputDecoration(labelText: 'ID'),
                  enabled: false,
                ),
              TextFormField(
                controller: _nomeCtrl,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: (v) => v!.trim().isEmpty ? 'Obrigatório' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Salvar')),
      ],
    );
  }
}
