import 'package:app/repositories/reacoes.repository.dart';
import 'package:app/server.dart';

class DetalhesAulaRepository {
  static final DetalhesAulaRepository instance =
      DetalhesAulaRepository._internal();

  DetalhesAulaRepository._internal();

  Future<DetalhesAula?> buscar(String idAula) async {
    try {
      final resultado = await get(urlFor("/aulas/$idAula"));
      return DetalhesAula.fromJson(resultado.data);
    } catch (e) {
      return null;
    }
  }
}

class DetalhesAula {
  final String id;
  final String nome;
  final String descricao;
  final String urlImagemCapa;
  final String urlVideo;
  final Duration duracao;
  final Curso curso;
  final List<Categoria> categorias;
  final bool concluida;
  final bool favorita;
  final TipoReacao? reacao;

  DetalhesAula({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.urlImagemCapa,
    required this.urlVideo,
    required this.duracao,
    required this.curso,
    required this.categorias,
    required this.concluida,
    required this.favorita,
    this.reacao,
  });

  factory DetalhesAula.fromJson(Map<String, dynamic> json) {
    var categoriasList =
        (json['categorias'] as List)
            .map((item) => Categoria.fromJson(item as Map<String, dynamic>))
            .toList();

    return DetalhesAula(
      id: json['id'] as String,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String,
      urlImagemCapa: json['urlImagemCapa'] as String? ?? '',
      urlVideo: json['urlVideo'] as String? ?? '',
      duracao: Duration(seconds: json['duracaoEmSegundos'] as int),
      curso: Curso.fromJson(json['curso'] as Map<String, dynamic>),
      categorias: categoriasList,
      concluida: json['concluida'] as bool? ?? false,
      favorita: json['favorita'] as bool? ?? false,
      reacao:
          json['reacao'] != null
              ? parseReacao(json['reacao'] as String?)
              : null,
    );
  }
}

class Curso {
  final String id;
  final String nome;

  Curso({required this.id, required this.nome});

  factory Curso.fromJson(Map<String, dynamic> json) {
    return Curso(id: json['id'] as String, nome: json['nome'] as String);
  }
}

class Categoria {
  final String id;
  final String nome;

  Categoria({required this.id, required this.nome});

  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(id: json['id'] as String, nome: json['nome'] as String);
  }
}
