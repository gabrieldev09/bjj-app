import 'dart:async';

import 'package:admin/models/curso.model.dart';
import 'package:admin/widgets/auth_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class CursoRepository {
  CursoRepository._(this._dio);
  final Dio _dio;

  static CursoRepository of(BuildContext ctx) =>
      CursoRepository._(ctx.read<AuthNotifier>().dio);

  /* cache local */
  List<CursoModel> _cursos = [];
  List<CursoModel> get cursos => List.unmodifiable(_cursos);

  /// GET /cursos
  Future<void> carregar() async {
    final r = await _dio.get('/cursos');
    _cursos =
        (r.data as List)
            .map((e) => CursoModel.fromJson(e as Map<String, dynamic>))
            .toList();
  }

  /// PUT /cursos/{id}
  Future<void> salvar(CursoModel c) async {
    await _dio.put('/cursos/${c.id}', data: c.toJson());
    // Depois do save, recarrega pra garantir consistência
    await carregar();
  }
}
