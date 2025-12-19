import 'package:admin/widgets/url_imagem_capa_picker.dart';
import 'package:flutter/material.dart';

class CursoCamposForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController idCtrl, nomeCtrl, descCtrl, urlCtrl;
  final bool habilitado;
  final void Function(bool) onToggleHab;
  final bool isEditing;

  const CursoCamposForm({
    required this.formKey,
    required this.idCtrl,
    required this.nomeCtrl,
    required this.descCtrl,
    required this.urlCtrl,
    required this.habilitado,
    required this.onToggleHab,
    required this.isEditing,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            children: [
              TextFormField(
                controller: idCtrl,
                decoration: const InputDecoration(labelText: 'ID'),
                enabled: !isEditing,
                validator: (v) => v!.trim().isEmpty ? 'Informe o ID' : null,
              ),
              TextFormField(
                controller: nomeCtrl,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: (v) => v!.trim().isEmpty ? 'Informe o nome' : null,
              ),
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Descrição'),
                maxLines: 3,
              ),

              // 👉 Novo picker de imagem
              UrlImagemCapaPicker(label: 'Imagem de capa', controller: urlCtrl),

              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Habilitado'),
                  const Spacer(),
                  Switch(value: habilitado, onChanged: onToggleHab),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
