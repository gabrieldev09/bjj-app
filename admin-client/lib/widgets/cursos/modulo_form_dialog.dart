import 'package:admin/models/modulo.model.dart';
import 'package:admin/widgets/url_imagem_capa_picker.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class ModuloFormDialog extends StatefulWidget {
  final ModuloModel? modulo;
  const ModuloFormDialog({super.key, this.modulo});

  @override
  State<ModuloFormDialog> createState() => _ModuloFormDialogState();
}

class _ModuloFormDialogState extends State<ModuloFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _idCtrl,
      _nomeCtrl,
      _descCtrl,
      _urlCtrl,
      _ordemCtrl;
  bool _habilitado = true;

  @override
  void initState() {
    super.initState();
    final m = widget.modulo;
    _idCtrl = TextEditingController(text: m?.id ?? const Uuid().v4());
    _nomeCtrl = TextEditingController(text: m?.nome ?? '');
    _descCtrl = TextEditingController(text: m?.descricao ?? '');
    _urlCtrl = TextEditingController(text: m?.urlImagemCapa ?? '');
    _ordemCtrl = TextEditingController(text: (m?.ordem ?? 0).toString());
    _habilitado = m?.habilitado ?? true;
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _nomeCtrl.dispose();
    _descCtrl.dispose();
    _urlCtrl.dispose();
    _ordemCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final novo = ModuloModel(
      id: _idCtrl.text.trim(),
      nome: _nomeCtrl.text.trim(),
      descricao: _descCtrl.text.trim(),
      urlImagemCapa: _urlCtrl.text.trim(),
      ordem: int.tryParse(_ordemCtrl.text.trim()) ?? 0,
      aulas: widget.modulo?.aulas ?? [],
      habilitado: _habilitado,
    );
    Navigator.pop(context, novo);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.modulo != null;
    return AlertDialog(
      title: Text(isEditing ? 'Editar módulo' : 'Novo módulo'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              children: [
                TextFormField(
                  controller: _idCtrl,
                  decoration: const InputDecoration(labelText: 'ID'),
                  enabled: !isEditing,
                  validator: (v) => v!.trim().isEmpty ? 'Informe o ID' : null,
                ),
                TextFormField(
                  controller: _nomeCtrl,
                  decoration: const InputDecoration(labelText: 'Nome'),
                  validator: (v) => v!.trim().isEmpty ? 'Informe o nome' : null,
                ),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Descrição'),
                  maxLines: 3,
                ),

                UrlImagemCapaPicker(
                  label: 'Imagem de capa',
                  controller: _urlCtrl,
                ),

                TextFormField(
                  controller: _ordemCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Ordem (número)',
                  ),
                  keyboardType: TextInputType.number,
                  validator:
                      (v) =>
                          int.tryParse(v!.trim()) == null
                              ? 'Informe um número'
                              : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Habilitado'),
                    const Spacer(),
                    Switch(
                      value: _habilitado,
                      onChanged: (v) => setState(() => _habilitado = v),
                    ),
                  ],
                ),
              ],
            ),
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
