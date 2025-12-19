import 'package:app/server.dart';
import 'package:flutter/material.dart';

class ImagemPrivadaWidget extends StatefulWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit boxFit;
  final AlignmentGeometry? alignment;

  const ImagemPrivadaWidget({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.boxFit = BoxFit.cover,
    this.alignment,
  });

  @override
  State<ImagemPrivadaWidget> createState() => _ImagemPrivadaWidgetState();
}

class _ImagemPrivadaWidgetState extends State<ImagemPrivadaWidget> {
  late Future<String?> _futureToken;
  bool _erroCarregamento = false;
  late UniqueKey _imageKey;

  @override
  void initState() {
    super.initState();
    _carregarImagem();
  }

  void _carregarImagem() {
    _imageKey = UniqueKey(); // força rebuild do Image.network
    _erroCarregamento = false;
    _futureToken = accessToken();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _futureToken,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasData && !_erroCarregamento) {
            return Image.network(
              widget.url,
              key: _imageKey,
              width: widget.width,
              height: widget.height,
              headers: {'Authorization': 'Bearer ${snapshot.data!}'},
              alignment: widget.alignment ?? Alignment.center,
              fit: widget.boxFit,
              errorBuilder: (context, error, stackTrace) {
                setState(() => _erroCarregamento = true);
                return _buildErro();
              },
            );
          } else {
            return _buildErro();
          }
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildErro() {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.broken_image, size: 40, color: Colors.grey),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                setState(_carregarImagem);
              },
              child: const Text("Recarregar"),
            ),
          ],
        ),
      ),
    );
  }
}
