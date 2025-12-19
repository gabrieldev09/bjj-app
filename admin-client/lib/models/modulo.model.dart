import 'package:admin/models/aula.model.dart';

class ModuloModel {
  final String id;
  final String nome;
  final String descricao;
  final String urlImagemCapa;
  final int ordem;
  final List<AulaModel> aulas;
  final bool habilitado;

  ModuloModel({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.urlImagemCapa,
    required this.ordem,
    required this.aulas,
    required this.habilitado,
  });

  factory ModuloModel.fromJson(Map<String, dynamic> json) {
    return ModuloModel(
      id: json['id'] as String,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String? ?? '',
      urlImagemCapa: json['urlImagemCapa'] as String? ?? '',
      ordem: json['ordem'] as int? ?? 0,
      habilitado: json['habilitado'] as bool? ?? false,
      aulas:
          (json['aulas'] as List<dynamic>?)
              ?.map((aula) => AulaModel.fromJson(aula as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'urlImagemCapa': urlImagemCapa,
      'ordem': ordem,
      'habilitado': habilitado,
      'aulas': aulas.map((aula) => aula.toJson()).toList(),
    };
  }

  ModuloModel copyWith({List<AulaModel>? aulas}) => ModuloModel(
    id: id,
    nome: nome,
    descricao: descricao,
    urlImagemCapa: urlImagemCapa,
    ordem: ordem,
    aulas: aulas ?? this.aulas,
    habilitado: habilitado,
  );
}
