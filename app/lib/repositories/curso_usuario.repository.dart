import 'package:app/server.dart';

class CursoUsuarioRepository {
  static final CursoUsuarioRepository instance =
      CursoUsuarioRepository._internal();

  CursoUsuarioRepository._internal();

  Future<CursoUsuario?> buscar(String idCurso) async {
    try {
      final resultado = await get(urlFor("/cursos/$idCurso/usuario"));
      return CursoUsuario.fromJson(resultado.data);
    } catch (e) {
      return null;
    }
  }

  Future<void> matricularUsuarioCurso(String idCurso) async {
    try {
      await post(urlFor("/cursos/$idCurso/matricular"));
    } catch (e) {
      throw Exception("Erro ao matricular no curso: $e");
    }
  }

  Future<void> arquivarCurso(String idCurso, bool arquivado) async {
    try {
      await post(urlFor("/cursos/$idCurso/arquivar/$arquivado"));
    } catch (e) {
      throw Exception("Erro ao arquivar curso: $e");
    }
  }
}

class CursoUsuario {
  final String id;
  final String nome;
  final bool arquivado;
  final String descricao;
  final String urlImagemCapa;
  final List<Modulo> modulos;

  CursoUsuario({
    required this.id,
    required this.nome,
    required this.arquivado,
    required this.descricao,
    required this.urlImagemCapa,
    required this.modulos,
  });

  factory CursoUsuario.fromJson(Map<String, dynamic> json) {
    var modulosList =
        (json['modulos'] as List)
            .map((item) => Modulo.fromJson(item as Map<String, dynamic>))
            .toList();

    return CursoUsuario(
      id: json['id'] as String,
      nome: json['nome'] as String,
      arquivado: json['arquivado'] as bool? ?? false,
      descricao: json['descricao'] as String,
      urlImagemCapa: json['urlImagemCapa'] as String? ?? '',
      modulos: modulosList,
    );
  }
}

class Modulo {
  final String nome;
  final List<Aula> aulas;

  Modulo({required this.nome, required this.aulas});

  factory Modulo.fromJson(Map<String, dynamic> json) {
    var aulasList =
        (json['aulas'] as List)
            .map((item) => Aula.fromJson(item as Map<String, dynamic>))
            .toList();

    return Modulo(nome: json['nome'] as String, aulas: aulasList);
  }
}

class Aula {
  final String id;
  final String nome;
  final String descricao;
  final Duration duracao;
  final bool concluida;
  final bool favorita;
  final String urlImagemCapa;
  final String urlVideo;
  final int ordem;

  Aula({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.duracao,
    required this.concluida,
    required this.favorita,
    required this.urlImagemCapa,
    required this.urlVideo,
    required this.ordem,
  });

  factory Aula.fromJson(Map<String, dynamic> json) {
    return Aula(
      id: json['id'] as String,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String,
      duracao: Duration(seconds: json['duracaoEmSegundos'] as int? ?? 0),
      concluida: json['concluida'] as bool? ?? false,
      favorita: json['favorita'] as bool? ?? false,
      urlImagemCapa: json['urlImagemCapa'] as String? ?? '',
      urlVideo: json['urlVideo'] as String? ?? '',
      ordem: json['ordem'] as int? ?? 0,
    );
  }
}
