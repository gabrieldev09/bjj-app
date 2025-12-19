import 'categoria.model.dart';

class AulaModel {
  final String id;
  final String nome;
  final String descricao;
  final String urlImagemCapa;
  final int ordem;
  final String urlVideo;
  final Duration duracao;
  final bool habilitado;
  final List<CategoriaModel> categorias; // pode vir como lista de ids

  AulaModel({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.urlImagemCapa,
    required this.ordem,
    required this.urlVideo,
    required this.duracao,
    required this.habilitado,
    required this.categorias,
  });

  factory AulaModel.fromJson(Map<String, dynamic> json) {
    // 1) duração: procura 'duracaoEmSegundos', depois 'duracao'
    final int segundos = json['duracaoEmSegundos'] ?? json['duracao'] ?? 0;

    // 2) categorias: pode vir lista de String ou de Map
    final dynamic rawCats = json['categorias'] ?? [];
    final List<CategoriaModel> cats =
        (rawCats as List).map((e) {
          if (e is String) {
            return CategoriaModel(id: e); // placeholder
          } else if (e is Map<String, dynamic>) {
            return CategoriaModel.fromJson(e);
          } else {
            throw FormatException('Categoria inválida: $e');
          }
        }).toList();

    return AulaModel(
      id: json['id'] as String,
      nome: json['nome'] as String? ?? '',
      descricao: json['descricao'] as String? ?? '',
      urlImagemCapa: json['urlImagemCapa'] as String? ?? '',
      ordem: json['ordem'] as int? ?? 0,
      urlVideo: json['urlVideo'] as String? ?? '',
      duracao: Duration(seconds: segundos),
      habilitado: json['habilitado'] as bool? ?? false,
      categorias: cats,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'descricao': descricao,
    'urlImagemCapa': urlImagemCapa,
    'ordem': ordem,
    'urlVideo': urlVideo,
    'duracaoEmSegundos': duracao.inSeconds,
    'habilitado': habilitado,
    // exporta só os IDs (o back-end só precisa disso)
    'categorias': categorias.map((c) => c.id).toList(),
  };
}
