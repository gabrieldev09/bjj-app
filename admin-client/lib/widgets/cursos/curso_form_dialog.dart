import 'package:admin/models/curso.model.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'cursos_campo_form.dart';

class CursoFormDialog extends StatefulWidget {
  final CursoModel? curso;
  const CursoFormDialog({super.key, this.curso});

  @override
  State<CursoFormDialog> createState() => _CursoFormDialogState();
}

class _CursoFormDialogState extends State<CursoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _idCtrl, _nomeCtrl, _descCtrl, _urlCtrl;
  bool _habilitado = true;

  @override
  void initState() {
    super.initState();
    final c = widget.curso;
    _idCtrl = TextEditingController(text: c?.id ?? const Uuid().v4());
    _nomeCtrl = TextEditingController(text: c?.nome ?? '');
    _descCtrl = TextEditingController(text: c?.descricao ?? '');
    _urlCtrl = TextEditingController(text: c?.urlImagemCapa ?? '');
    _habilitado = c?.habilitado ?? true;
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _nomeCtrl.dispose();
    _descCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final novo = CursoModel(
      id: _idCtrl.text.trim(),
      nome: _nomeCtrl.text.trim(),
      descricao: _descCtrl.text.trim(),
      urlImagemCapa: _urlCtrl.text.trim(),
      modulos: widget.curso?.modulos ?? [],
      habilitado: _habilitado,
    );
    Navigator.pop(context, novo);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.curso != null;
    return AlertDialog(
      title: Text(isEditing ? 'Editar curso' : 'Novo curso'),
      content: CursoCamposForm(
        formKey: _formKey,
        idCtrl: _idCtrl,
        nomeCtrl: _nomeCtrl,
        descCtrl: _descCtrl,
        urlCtrl: _urlCtrl,
        habilitado: _habilitado,
        onToggleHab: (v) => setState(() => _habilitado = v),
        isEditing: isEditing,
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
