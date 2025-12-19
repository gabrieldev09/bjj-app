import 'package:app/server.dart';

class PesquisaRepository {
  static final PesquisaRepository instance = PesquisaRepository._internal();

  PesquisaRepository._internal();

  Future<SugestoesPesquisa?> buscarSugestoesPesquisa() async {
    final resultado = await get(urlFor("/pesquisa/sugestoes"));
    return SugestoesPesquisa.fromJson(resultado.data);
  }

  Future<ResultadoPesquisa> pesquisar(String termo) async {
    final resultado = await get(
      urlFor("/pesquisa"),
      queryParameters: {'termo': termo},
    );
    return ResultadoPesquisa.fromJson(resultado.data);
  }

  Future<void> registrarAcessoAulaPesquisa({required Aula aula}) async {
    await post(urlFor("/pesquisa/acesso/${aula.id}"));
  }
}

class ResultadoPesquisa {
  final List<Aula> aulas;

  ResultadoPesquisa({required this.aulas});

  factory ResultadoPesquisa.fromJson(Map<String, dynamic> json) {
    var list = json['aulas'] as List;
    List<Aula> aulasList = list.map((i) => Aula.fromJson(i)).toList();

    return ResultadoPesquisa(aulas: aulasList);
  }
}

class Aula {
  final String id;
  final String nome;
  final String descricao;
  final String urlImagem;
  final Duration duracao;

  Aula({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.urlImagem,
    required this.duracao,
  });

  factory Aula.fromJson(Map<String, dynamic> json) {
    final duracaoEmSegundos = json['duracaoEmSegundos'] as int? ?? 0;
    return Aula(
      id: json['id'] as String,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String,
      urlImagem: json['urlImagem'] as String,
      duracao: Duration(seconds: duracaoEmSegundos),
    );
  }
}

class SugestoesPesquisa {
  final PrincipaisPesquisas principaisPesquisas;
  final PrincipaisCategorias principaisCategorias;

  SugestoesPesquisa({
    required this.principaisPesquisas,
    required this.principaisCategorias,
  });

  factory SugestoesPesquisa.fromJson(Map<String, dynamic> json) {
    return SugestoesPesquisa(
      principaisPesquisas: PrincipaisPesquisas.fromJson(
        json['principaisPesquisas'],
      ),
      principaisCategorias: PrincipaisCategorias.fromJson(
        json['principaisCategorias'],
      ),
    );
  }
}

class PrincipaisPesquisas {
  final List<Pesquisa> pesquisas;

  PrincipaisPesquisas({required this.pesquisas});

  factory PrincipaisPesquisas.fromJson(Map<String, dynamic> json) {
    var list = json['pesquisas'] as List;
    List<Pesquisa> pesquisasList =
        list.map((i) => Pesquisa.fromJson(i)).toList();

    return PrincipaisPesquisas(pesquisas: pesquisasList);
  }
}

class Pesquisa {
  final String termo;

  Pesquisa({required this.termo});

  factory Pesquisa.fromJson(Map<String, dynamic> json) {
    return Pesquisa(termo: json['termo'] as String);
  }
}

class PrincipaisCategorias {
  final List<Categoria> categorias;

  PrincipaisCategorias({required this.categorias});

  factory PrincipaisCategorias.fromJson(Map<String, dynamic> json) {
    var list = json['categorias'] as List;
    List<Categoria> categoriasList =
        list.map((i) => Categoria.fromJson(i)).toList();

    return PrincipaisCategorias(categorias: categoriasList);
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
