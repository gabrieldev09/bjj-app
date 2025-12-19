import 'package:app/server.dart';

class RegistroVisualizacaoAulaRepository {
  static final RegistroVisualizacaoAulaRepository instance =
      RegistroVisualizacaoAulaRepository._internal();

  RegistroVisualizacaoAulaRepository._internal();

  Future<void> registrar(String idAula) async {
    try {
      await post(urlFor("/aulas/$idAula/visualizacao"));
    } catch (e) {
      // Tratar erro de registro de visualização
      print("Erro ao registrar visualização da aula: $e");
    }
  }
}
