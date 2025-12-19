import 'package:app/server.dart';
import 'package:flutter/foundation.dart';

class ConcluirAulasRepository {
  static final ConcluirAulasRepository instance =
      ConcluirAulasRepository._internal();

  final Map<String, bool> _cache = {};

  ConcluirAulasRepository._internal();

  bool isConcluidaCache(String idAula, {bool defaultValue = false}) {
    return _cache[idAula] ?? defaultValue;
  }

  Future<bool> isConcluida(String idAula) async {
    try {
      final resultado = await get(urlFor("/aulas/$idAula/concluida"));
      final concluida = resultado.data['concluida'] as bool;
      _cache[idAula] = concluida;
      return concluida;
    } catch (e) {
      if (kDebugMode) {
        print("Erro ao verificar se a aula foi concluída: $e");
      }
      return false;
    }
  }

  Future<void> marcarComoConcluida(String idAula, bool concluida) async {
    try {
      await post(urlFor("/aulas/$idAula/concluir/$concluida"));
      _cache[idAula] = concluida;
    } catch (e) {
      if (kDebugMode) {
        print("Erro ao marcar aula como concluída: $e");
      }
    }
  }
}
