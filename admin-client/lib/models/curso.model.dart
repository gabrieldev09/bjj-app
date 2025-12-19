import 'package:admin/models/modulo.model.dart';

class CursoModel {
  final String id;
  final String nome;
  final String descricao;
  final String urlImagemCapa;
  final List<ModuloModel> modulos;
  final bool habilitado;

  CursoModel({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.urlImagemCapa,
    required this.modulos,
    required this.habilitado,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'descricao': descricao,
    'urlImagemCapa': urlImagemCapa,
    'habilitado': habilitado,
    'modulos': modulos.map((m) => m.toJson()).toList(),
  };

  factory CursoModel.fromJson(Map<String, dynamic> j) => CursoModel(
    id: j['id'],
    nome: j['nome'],
    descricao: j['descricao'] ?? '',
    urlImagemCapa: j['urlImagemCapa'] ?? '',
    habilitado: j['habilitado'] ?? true,
    modulos:
        (j['modulos'] as List).map((m) => ModuloModel.fromJson(m)).toList(),
  );

  CursoModel copyWith({List<ModuloModel>? modulos}) => CursoModel(
    id: id,
    nome: nome,
    descricao: descricao,
    urlImagemCapa: urlImagemCapa,
    modulos: modulos ?? this.modulos,
    habilitado: habilitado,
  );
}
