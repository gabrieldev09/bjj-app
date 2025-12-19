import 'package:app/server.dart';

class DestaquesRepository {
  static final DestaquesRepository instance = DestaquesRepository._internal();

  DestaquesRepository._internal();

  Future<Destaques> buscar() async {
    final response = await get(urlFor("/destaques"));
    return Destaques.fromJson(response.data);
  }
}

class Destaques {
  final DestaquesSlider slider;
  final DestaquesGrid grid;
  final List<Curso> cursos;

  Destaques({required this.slider, required this.grid, required this.cursos});

  factory Destaques.fromJson(Map<String, dynamic> json) {
    return Destaques(
      slider: DestaquesSlider.fromJson(json['slider']),
      grid: DestaquesGrid.fromJson(json['grid']),
      cursos:
          (json['cursos'] as List)
              .map((curso) => Curso.fromJson(curso))
              .toList(),
    );
  }
}

class DestaquesSlider {
  final List<DestaqueSlider> destaques;

  DestaquesSlider({required this.destaques});

  factory DestaquesSlider.fromJson(Map<String, dynamic> json) {
    var list = json['destaques'] as List;
    List<DestaqueSlider> destaqueList =
        list.map((i) => DestaqueSlider.fromJson(i)).toList();
    return DestaquesSlider(destaques: destaqueList);
  }
}

class DestaqueSlider {
  final String idAula;
  final String titulo;
  final String descricao;
  final String urlImagemCapa;

  DestaqueSlider({
    required this.idAula,
    required this.titulo,
    required this.descricao,
    required this.urlImagemCapa,
  });

  factory DestaqueSlider.fromJson(Map<String, dynamic> json) {
    return DestaqueSlider(
      idAula: json['idAula'] as String,
      titulo: json['titulo'] as String,
      descricao: json['descricao'] as String,
      urlImagemCapa: (json['urlImagemCapa'] ?? "") as String,
    );
  }
}

class DestaquesGrid {
  final List<CategoriaDestaqueGrid> categorias;

  DestaquesGrid({required this.categorias});

  factory DestaquesGrid.fromJson(Map<String, dynamic> json) {
    var list = json['categorias'] as List;
    List<CategoriaDestaqueGrid> categoriaList =
        list.map((i) => CategoriaDestaqueGrid.fromJson(i)).toList();
    return DestaquesGrid(categorias: categoriaList);
  }
}

class CategoriaDestaqueGrid {
  final String id;
  final String nome;
  final List<DestaqueGrid> aulas;

  CategoriaDestaqueGrid({
    required this.id,
    required this.nome,
    required this.aulas,
  });

  factory CategoriaDestaqueGrid.fromJson(Map<String, dynamic> json) {
    var list = json['aulas'] as List;
    List<DestaqueGrid> destaqueList =
        list.map((i) => DestaqueGrid.fromJson(i)).toList();
    return CategoriaDestaqueGrid(
      id: json['id'] as String,
      nome: json['nome'] as String,
      aulas: destaqueList,
    );
  }
}

class DestaqueGrid {
  final String idAula;
  final String titulo;
  final String urlImagemCapa;

  DestaqueGrid({
    required this.idAula,
    required this.titulo,
    required this.urlImagemCapa,
  });

  factory DestaqueGrid.fromJson(Map<String, dynamic> json) {
    return DestaqueGrid(
      idAula: json['idAula'] as String,
      titulo: json['titulo'] as String,
      urlImagemCapa: (json['urlImagemCapa'] ?? "") as String,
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
