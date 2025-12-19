class CategoriaModel {
  final String id;
  final String nome;
  final bool habilitado;

  const CategoriaModel({
    required this.id,
    this.nome = '',
    this.habilitado = true,
  });

  factory CategoriaModel.fromJson(Map<String, dynamic> j) => CategoriaModel(
    id: j['id'] as String,
    nome: j['nome'] as String? ?? '',
    habilitado: j['habilitado'] as bool? ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'habilitado': habilitado,
  };
}
