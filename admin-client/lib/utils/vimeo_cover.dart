import 'dart:convert';

import 'package:http/http.dart' as http;

/// Retorna a URL do thumbnail no tamanho desejado (default 1280×720).
/// Retorna null se o vídeo não existir ou se o oEmbed falhar.
Future<String?> fetchVimeoThumbnail(
  String videoUrl, {
  int width = 1280,
  int? height,
}) async {
  // Altura padrão mantém 16:9
  height ??= (width * 9 ~/ 16);

  // Monta o endpoint oEmbed
  final encodedVideoUrl = Uri.encodeComponent(videoUrl);
  final uri = Uri.parse(
    'https://vimeo.com/api/oembed.json?url=$encodedVideoUrl&width=$width&height=$height',
  );

  final res = await http.get(uri);
  if (res.statusCode != 200) return null;

  final data = jsonDecode(res.body) as Map<String, dynamic>;
  return data['thumbnail_url'] as String?;
}
