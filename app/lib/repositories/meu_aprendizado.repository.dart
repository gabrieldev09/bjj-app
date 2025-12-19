import 'package:app/server.dart';
import 'package:flutter/foundation.dart';

class MeuAprendizadoRepository {
  static final MeuAprendizadoRepository instance =
      MeuAprendizadoRepository._internal();

  MeuAprendizadoRepository._internal();

  Future<ResultadoConsulta?> buscar() async {
    try {
      final resultado = await get(urlFor("/cursos/usuario"));
      return ResultadoConsulta.fromJson(resultado.data);
    } catch (e) {
      if (kDebugMode) {
        print("Erro ao buscar cursos do usuário: $e");
      }
      return null;
    }
  }
}

class ResultadoConsulta {
  final List<Curso> todos;
  final List<Curso> arquivados;
  final List<Curso> baixados;

  ResultadoConsulta({
    required this.todos,
    required this.arquivados,
    required this.baixados,
  });

  factory ResultadoConsulta.fromJson(Map<String, dynamic> json) {
    var todosList =
        (json['todos'] as List).map((item) => Curso.fromJson(item)).toList();
    var arquivadosList =
        (json['arquivados'] as List)
            .map((item) => Curso.fromJson(item))
            .toList();
    var baixadosList =
        (json['baixados'] as List).map((item) => Curso.fromJson(item)).toList();

    return ResultadoConsulta(
      todos: todosList,
      arquivados: arquivadosList,
      baixados: baixadosList,
    );
  }
}

class Curso {
  final String id;
  final String nome;
  final int totalAulas;
  final int progresso;
  final bool baixar;
  final bool arquivado;
  final String urlImagemCapa;

  Curso({
    required this.id,
    required this.nome,
    required this.totalAulas,
    required this.progresso,
    required this.baixar,
    required this.arquivado,
    required this.urlImagemCapa,
  });

  factory Curso.fromJson(Map<String, dynamic> json) {
    return Curso(
      id: json['id'] as String,
      nome: json['nome'] as String,
      totalAulas: json['totalAulas'] as int,
      progresso: json['progresso'] as int,
      baixar: json['baixar'] as bool,
      arquivado: json['arquivado'] as bool,
      urlImagemCapa: json['urlImagemCapa'] as String,
    );
  }
}
