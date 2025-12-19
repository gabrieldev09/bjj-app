import 'dart:typed_data';

import 'package:admin/repositories/imagem.repository.dart';
import 'package:admin/utils/vimeo_cover.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

/// Campo reutilizável: mostra miniatura e permite
///  * escolher no servidor
///  * subir arquivo local
///  * baixar capa do Vimeo
class UrlImagemCapaPicker extends StatefulWidget {
  const UrlImagemCapaPicker({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  State<UrlImagemCapaPicker> createState() => _UrlImagemCapaPickerState();
}

class _UrlImagemCapaPickerState extends State<UrlImagemCapaPicker> {
  late ImagemRepository _repo;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _repo = ImagemRepository.of(context);
  }

  /* ═════════ UI PRINCIPAL ═════════ */
  @override
  Widget build(BuildContext context) {
    final url = widget.controller.text.trim();
    return InkWell(
      onTap: _openChooser,
      child: InputDecorator(
        decoration: InputDecoration(labelText: widget.label),
        child: Stack(
          alignment: Alignment.center,
          children: [
            url.isEmpty
                ? const Icon(Icons.add_photo_alternate_outlined, size: 40)
                : Image.network(url, height: 120, fit: BoxFit.cover),
            if (_busy)
              Container(
                color: Colors.black45,
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /* ═════════ CHOOSER DIALOG ═════════ */
  Future<void> _openChooser() async {
    await showDialog(
      context: context,
      builder:
          (ctx) => Dialog(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.controller.text.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Image.network(
                          widget.controller.text,
                          height: 150,
                        ),
                      ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Usar imagem do servidor'),
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await _pickFromServer();
                      },
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.file_upload_outlined),
                      label: const Text('Carregar nova imagem'),
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await _uploadNew();
                      },
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.video_library_outlined),
                      label: const Text('Carregar do Vimeo'),
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await _uploadFromVimeo();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  /* ───────── 1) Escolher existente ───────── */
  Future<void> _pickFromServer() async {
    final selecionada = await showDialog<String>(
      context: context,
      builder: (_) => _SelecaoImagemServidor(repo: _repo),
    );
    if (selecionada != null) _atualizaUrl(selecionada);
  }

  /* ───────── 2) Upload local ───────── */
  Future<void> _uploadNew() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'webp'],
      withData: kIsWeb,
    );
    if (result == null) return;

    setState(() => _busy = true);
    try {
      final file = result.files.single;
      final url = await _repo.upload(file);
      _atualizaUrl(url);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /* ───────── 3) Vimeo ───────── */
  /* ───────── 3) Vimeo ───────── */
  Future<void> _uploadFromVimeo() async {
    final vimeoUrl = await _askVimeoUrl();
    if (vimeoUrl == null || vimeoUrl.isEmpty) return;

    setState(() => _busy = true);
    try {
      final thumb = await fetchVimeoThumbnail(vimeoUrl.trim());
      if (thumb == null) {
        _showError('Não foi possível obter a thumbnail.');
        return;
      }

      final res = await http.get(Uri.parse(thumb));
      if (res.statusCode != 200) {
        _showError('Falha ao baixar a imagem ($thumb).');
        return;
      }

      /* -------- detectar extensão -------- */
      final path = Uri.parse(thumb).pathSegments.last; // ex.: 12345.jpg
      String? ext;
      final dot = path.lastIndexOf('.');
      if (dot > 0 && dot < path.length - 1) {
        ext = path.substring(dot + 1).toLowerCase(); // jpg, webp…
        if (!['jpg', 'jpeg', 'webp', 'png'].contains(ext)) {
          ext = null; // extensão não reconhecida
        }
      }
      ext ??= 'png'; // padrão se vazio

      final fileName = '${const Uuid().v4()}.$ext';

      final saved = await _repo.uploadBytes(
        res.bodyBytes as Uint8List,
        fileName,
      );
      _atualizaUrl(saved);
    } catch (e) {
      _showError('Erro: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askVimeoUrl() async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('URL do vídeo no Vimeo'),
            content: TextField(
              controller: ctrl,
              decoration: const InputDecoration(
                hintText: 'https://vimeo.com/12345678',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  void _showError(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  /* ───────── util ───────── */
  void _atualizaUrl(String url) {
    widget.controller.text = url;
    widget.onChanged?.call(url);
    setState(() {});
  }
}

/* ═════════ GRID de seleção no servidor ═════════ */
class _SelecaoImagemServidor extends StatelessWidget {
  const _SelecaoImagemServidor({required this.repo});
  final ImagemRepository repo;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: repo.listar(),
      builder: (_, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Dialog(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }
        final imagens = snap.data ?? [];
        return Dialog(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: imagens.length,
            itemBuilder:
                (_, i) => InkWell(
                  onTap: () => Navigator.pop(context, imagens[i]),
                  child: Image.network(imagens[i], fit: BoxFit.cover),
                ),
          ),
        );
      },
    );
  }
}
