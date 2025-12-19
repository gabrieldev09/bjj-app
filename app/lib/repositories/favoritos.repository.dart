import 'package:app/server.dart';

class FavoritosRepository {
  static final FavoritosRepository instance = FavoritosRepository._internal();

  final Map<String, bool> _cache = {};

  FavoritosRepository._internal();

  bool isFavoritoCache(String idAula, {bool defaultValue = false}) {
    return _cache[idAula] ?? defaultValue;
  }

  Future<bool> isFavorito(String idAula) async {
    try {
      final resultado = await get(urlFor("/favoritos/$idAula/favorito"));
      final favorita = resultado.data['favorito'] as bool;
      _cache[idAula] = favorita;
      return favorita;
    } catch (e) {
      // Tratar erro de verificação de favorito
      print("Erro ao verificar se a aula é favorita: $e");
      return false;
    }
  }

  Future<void> marcarComoFavorito(String idAula, bool favorito) async {
    try {
      _cache[idAula] = favorito;
      await post(urlFor("/favoritos/$idAula/marcar/$favorito"));
    } catch (e) {
      // Tratar erro ao marcar como favorito
      print("Erro ao marcar aula como favorita: $e");
    }
  }

  Future<Resultado?> buscar() async {
    try {
      final resultado = await get(urlFor("/favoritos"));
      return Resultado.fromJson(resultado.data);
    } catch (e) {
      // Tratar erro ao buscar favoritos
      print("Erro ao buscar favoritos: $e");
      return null;
    }
  }
}

class Resultado {
  final List<Aula> aulas;

  Resultado({required this.aulas});

  factory Resultado.fromJson(Map<String, dynamic> json) {
    var aulasList =
        (json['aulas'] as List)
            .map((item) => Aula.fromJson(item as Map<String, dynamic>))
            .toList();

    return Resultado(aulas: aulasList);
  }
}

class Aula {
  final String id;
  final String nome;
  final String descricao;
  final String urlImagemCapa;
  final Duration duracao;

  Aula({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.urlImagemCapa,
    required this.duracao,
  });

  factory Aula.fromJson(Map<String, dynamic> json) {
    return Aula(
      id: json['id'] as String,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String,
      urlImagemCapa: json['urlImagem'] as String,
      duracao: Duration(seconds: json['duracaoEmSegundos'] as int),
    );
  }
}
