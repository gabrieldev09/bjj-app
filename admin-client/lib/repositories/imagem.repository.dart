import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../widgets/auth_notifier.dart';

class ImagemRepository {
  ImagemRepository._(this._dio);
  final Dio _dio;

  static ImagemRepository of(BuildContext ctx) =>
      ImagemRepository._(ctx.read<AuthNotifier>().dio);

  /* ───────── LISTAR ───────── */
  Future<List<String>> listar() async {
    final r = await _dio.get('/imagens');
    return (r.data as List).map((e) => e['url'] as String).toList();
  }

  /* ───────── UPLOAD (arquivo local ou bytes) ───────── */
  Future<String> upload(
    PlatformFile picked, {
    void Function(int, int)? onProgress,
  }) async {
    MultipartFile mf;
    if (kIsWeb) {
      mf = MultipartFile.fromBytes(
        picked.bytes!,
        filename: picked.name,
        contentType: _guessContentType(picked.extension),
      );
    } else {
      mf = await MultipartFile.fromFile(
        picked.path!,
        filename: p.basename(picked.path!),
        contentType: _guessContentType(picked.extension),
      );
    }
    final form = FormData.fromMap({'arquivo': mf});
    final r = await _dio.post(
      '/imagens',
      data: form,
      onSendProgress: onProgress,
    );
    return r.data['url'] as String;
  }

  Future<String> uploadBytes(
    Uint8List bytes,
    String filename, {
    void Function(int, int)? onProgress,
  }) async {
    final mf = MultipartFile.fromBytes(
      bytes,
      filename: filename,
      contentType: _guessContentType(
        p.extension(filename).replaceFirst('.', ''),
      ),
    );
    final r = await _dio.post(
      '/imagens',
      data: FormData.fromMap({'arquivo': mf}),
      onSendProgress: onProgress,
    );
    return r.data['url'] as String;
  }

  /* ───────── util ───────── */
  /* …conteúdo acima é igual… */
  MediaType? _guessContentType(String? ext) {
    switch (ext?.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'webp':
        return MediaType('image', 'webp');
      case 'png': // 👈 NOVO
        return MediaType('image', 'png');
      default:
        return null;
    }
  }
}
