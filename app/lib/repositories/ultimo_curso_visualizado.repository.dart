import 'package:flutter/foundation.dart';

import '../server.dart';

class UltimoCursoVisualizadoRepository {
  static final UltimoCursoVisualizadoRepository instance =
      UltimoCursoVisualizadoRepository._internal();

  UltimoCursoVisualizadoRepository._internal();

  Future<Resultado> buscar() async {
    try {
      final resultado = await get(urlFor("/cursos/ultimo_visualizado"));
      return Resultado.fromJson(resultado.data);
    } catch (e) {
      if (kDebugMode) {
        print("Erro ao buscar último curso visualizado: $e");
      }
      return Resultado(encontrado: false);
    }
  }
}

class Resultado {
  final bool encontrado;
  final Curso? curso;

  Resultado({required this.encontrado, this.curso});

  factory Resultado.fromJson(Map<String, dynamic> json) {
    final encontrado = json['encontrado'] as bool? ?? false;

    if (!encontrado) {
      return Resultado(encontrado: false);
    }

    return Resultado(
      encontrado: json['encontrado'] as bool,
      curso:
          json.containsKey('curso')
              ? Curso.fromJson(json['curso'] as Map<String, dynamic>)
              : null,
    );
  }
}

class Curso {
  final String id;
  final String nome;
  final String urlImagemCapa;

  Curso({required this.id, required this.nome, required this.urlImagemCapa});

  factory Curso.fromJson(Map<String, dynamic> json) {
    return Curso(
      id: json['id'] as String,
      nome: json['nome'] as String,
      urlImagemCapa: json['urlImagemCapa'] as String? ?? '',
    );
  }
}
