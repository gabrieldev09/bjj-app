// vimeo_player_asset_loader.dart
import 'package:flutter/services.dart' show rootBundle;

class VimeoPlayerAssetLoader {
  VimeoPlayerAssetLoader._();
  static final VimeoPlayerAssetLoader instance = VimeoPlayerAssetLoader._();

  String? _cached;

  Future<String> loadJs() async {
    if (_cached != null) return _cached!;
    _cached = await rootBundle.loadString('assets/vimeo/player.js'); // minified
    return _cached!;
  }
}
