import 'dart:convert';

import 'package:http/http.dart' as http;

Future<Duration?> fetchVimeoDuration(String videoUrl) async {
  // Monta a URL do oEmbed
  final encoded = Uri.encodeComponent(videoUrl);
  final uri = Uri.parse('https://vimeo.com/api/oembed.json?url=$encoded');

  final res = await http.get(uri);
  if (res.statusCode != 200) return null;

  final data = jsonDecode(res.body) as Map<String, dynamic>;

  final seconds = data['duration'];
  if (seconds is int) {
    return Duration(seconds: seconds);
  }
  return null; // campo inesperado ou ausente
}
