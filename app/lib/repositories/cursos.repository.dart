import 'package:app/server.dart';

class CursosRepository {
  static final CursosRepository instance = CursosRepository._internal();

  CursosRepository._internal();

  Future<Resultado> buscar() async {
    final response = await get(urlFor("/cursos"));
    return Resultado.fromJson(response.data);
  }
}

class Resultado {
  final List<Curso> cursos;

  Resultado({required this.cursos});

  factory Resultado.fromJson(Map<String, dynamic> json) {
    return Resultado(
      cursos:
          (json['cursos'] as List)
              .map((curso) => Curso.fromJson(curso))
              .toList(),
    );
  }
}

class Curso {
  final String id;
  final String nome;
  final String descricao;
  final String urlImagemCapa;
  final bool matriculado;

  Curso({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.urlImagemCapa,
    required this.matriculado,
  });

  factory Curso.fromJson(Map<String, dynamic> json) {
    return Curso(
      id: json['id'] as String,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String,
      urlImagemCapa: (json['urlImagemCapa'] ?? "") as String,
      matriculado: json['matriculado'] as bool,
    );
  }
}
