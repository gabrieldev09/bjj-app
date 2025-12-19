import 'dart:async';

import 'package:admin/models/aula.model.dart';
import 'package:admin/models/categoria.model.dart';
import 'package:admin/repositories/categoria.repository.dart';
import 'package:admin/utils/vimeo_duration.dart'; // 👈 NOVO
import 'package:admin/widgets/url_imagem_capa_picker.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class AulaFormDialog extends StatefulWidget {
  final AulaModel? aula;
  const AulaFormDialog({super.key, this.aula});

  @override
  State<AulaFormDialog> createState() => _AulaFormDialogState();
}

class _AulaFormDialogState extends State<AulaFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _idCtrl,
      _nomeCtrl,
      _descCtrl,
      _urlImgCtrl,
      _urlVideoCtrl,
      _ordemCtrl,
      _duracaoSegCtrl;

  bool _habilitado = true;

  /* categorias */
  late CategoriaRepository _repo;
  List<CategoriaModel> _todasCategorias = [];
  late Set<String> _selecionadas;
  bool _loadingCats = true;

  /* debounce para URL */
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final a = widget.aula;
    _idCtrl = TextEditingController(text: a?.id ?? const Uuid().v4());
    _nomeCtrl = TextEditingController(text: a?.nome ?? '');
    _descCtrl = TextEditingController(text: a?.descricao ?? '');
    _urlImgCtrl = TextEditingController(text: a?.urlImagemCapa ?? '');
    _urlVideoCtrl = TextEditingController(text: a?.urlVideo ?? '');
    _ordemCtrl = TextEditingController(text: (a?.ordem ?? 0).toString());
    _duracaoSegCtrl = TextEditingController(
      text: (a?.duracao.inSeconds ?? 0).toString(),
    );
    _habilitado = a?.habilitado ?? true;
    _selecionadas = (a?.categorias ?? []).map((c) => c.id).toSet();

    /* listener para buscar duração */
    _urlVideoCtrl.addListener(_onVideoUrlChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _repo = CategoriaRepository.of(context);
    _fetchCategorias();
  }

  Future<void> _fetchCategorias() async {
    await _repo.carregar();
    if (mounted) {
      setState(() {
        _todasCategorias = _repo.categorias;
        _loadingCats = false;
      });
    }
  }

  /* ------------ Vimeo duration ------------ */
  void _onVideoUrlChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 700), () async {
      final url = _urlVideoCtrl.text.trim();
      if (url.isEmpty) return;

      final dur = await fetchVimeoDuration(url);
      if (dur != null && mounted) {
        setState(() {
          _duracaoSegCtrl.text = dur.inSeconds.toString();
        });
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _urlVideoCtrl.removeListener(_onVideoUrlChanged);

    _idCtrl.dispose();
    _nomeCtrl.dispose();
    _descCtrl.dispose();
    _urlImgCtrl.dispose();
    _urlVideoCtrl.dispose();
    _ordemCtrl.dispose();
    _duracaoSegCtrl.dispose();
    super.dispose();
  }

  /* ------------ salvar ------------ */
  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final categoriasEscolhidas = _todasCategorias
        .where((c) => _selecionadas.contains(c.id))
        .toList(growable: false);

    final aula = AulaModel(
      id: _idCtrl.text.trim(),
      nome: _nomeCtrl.text.trim(),
      descricao: _descCtrl.text.trim(),
      urlImagemCapa: _urlImgCtrl.text.trim(),
      ordem: int.tryParse(_ordemCtrl.text.trim()) ?? 0,
      urlVideo: _urlVideoCtrl.text.trim(),
      duracao: Duration(
        seconds: int.tryParse(_duracaoSegCtrl.text.trim()) ?? 0,
      ),
      habilitado: _habilitado,
      categorias: categoriasEscolhidas,
    );
    Navigator.pop(context, aula);
  }

  /* ------------ UI ------------ */
  @override
  Widget build(BuildContext context) {
    final isEditing = widget.aula != null;

    return AlertDialog(
      title: Text(isEditing ? 'Editar aula' : 'Nova aula'),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _idCtrl,
                  decoration: const InputDecoration(labelText: 'ID'),
                  enabled: !isEditing,
                  validator: (v) => v!.trim().isEmpty ? 'Obrigatório' : null,
                ),
                TextFormField(
                  controller: _nomeCtrl,
                  decoration: const InputDecoration(labelText: 'Nome'),
                  validator: (v) => v!.trim().isEmpty ? 'Obrigatório' : null,
                ),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Descrição'),
                  maxLines: 2,
                ),

                UrlImagemCapaPicker(
                  label: 'Imagem de capa',
                  controller: _urlImgCtrl,
                ),

                TextFormField(
                  controller: _urlVideoCtrl,
                  decoration: const InputDecoration(labelText: 'URL do vídeo'),
                ),
                TextFormField(
                  controller: _ordemCtrl,
                  decoration: const InputDecoration(labelText: 'Ordem'),
                  keyboardType: TextInputType.number,
                ),
                TextFormField(
                  controller: _duracaoSegCtrl,
                  decoration: const InputDecoration(labelText: 'Duração (seg)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),

                /* Categorias */
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Categorias',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                _loadingCats
                    ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: CircularProgressIndicator(),
                    )
                    : Wrap(
                      spacing: 4,
                      children:
                          _todasCategorias
                              .map(
                                (cat) => FilterChip(
                                  label: Text(cat.nome),
                                  selected: _selecionadas.contains(cat.id),
                                  onSelected:
                                      (sel) => setState(() {
                                        sel
                                            ? _selecionadas.add(cat.id)
                                            : _selecionadas.remove(cat.id);
                                      }),
                                ),
                              )
                              .toList(),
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
