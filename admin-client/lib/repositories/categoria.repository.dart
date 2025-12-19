import 'package:admin/models/categoria.model.dart';
import 'package:admin/widgets/auth_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class CategoriaRepository {
  // singleton
  static CategoriaRepository of(BuildContext ctx) =>
      CategoriaRepository._(ctx.read<AuthNotifier>().dio);

  CategoriaRepository._(this._dio);

  final Dio _dio;

  List<CategoriaModel> _categorias = [];
  List<CategoriaModel> get categorias => List.unmodifiable(_categorias);

  /// GET /categorias
  Future<void> carregar() async {
    final res = await _dio.get('/categorias');
    _categorias =
        (res.data as List).map((e) => CategoriaModel.fromJson(e)).toList();
  }

  /// POST (novo) ou PUT (update) conforme presença do id na lista
  Future<void> salvar(CategoriaModel categoria) async {
    if (_categorias.any((c) => c.id == categoria.id)) {
      // update
      await _dio.put('/categorias/${categoria.id}', data: categoria.toJson());
      _categorias =
          _categorias.map((c) => c.id == categoria.id ? categoria : c).toList();
    } else {
      // create
      final res = await _dio.post('/categorias', data: categoria.toJson());
      final salvo = CategoriaModel.fromJson(res.data);
      _categorias.add(salvo);
    }
  }
}
