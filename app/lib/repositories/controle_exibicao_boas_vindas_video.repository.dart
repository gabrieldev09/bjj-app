import 'package:app/repositories/firebase_remote_config.repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ControleExibicaoBoasVindasVideoRepository {
  static final ControleExibicaoBoasVindasVideoRepository instance =
      ControleExibicaoBoasVindasVideoRepository._internal();

  ControleExibicaoBoasVindasVideoRepository._internal();

  static const _chaveExibido = 'boas_vindas_video_exibido';

  late String _urlVideo;
  String get urlVideo => _urlVideo;

  bool _foiExibido = false;

  bool get foiExibido => _foiExibido;

  /// Deve ser chamado na inicialização do app.
  Future<void> inicializar() async {
    final prefs = await SharedPreferences.getInstance();
    _foiExibido = prefs.getBool(_chaveExibido) ?? false;
    _urlVideo = FirebaseRemoteConfigRepository.instance.getString(
      "urlVideoBoasVindas",
    );
  }

  /// Marca como exibido e persiste no dispositivo.
  Future<void> marcarComoExibido() async {
    _foiExibido = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_chaveExibido, true);
  }
}
