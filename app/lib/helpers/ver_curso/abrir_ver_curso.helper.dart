import 'package:app/pages/ver_curso/ver_curso.page.dart';
import 'package:flutter/material.dart';

class AbrirVerCursoHelper {
  final State state;

  AbrirVerCursoHelper._internal(this.state);

  factory AbrirVerCursoHelper.of(State state) {
    return AbrirVerCursoHelper._internal(state);
  }

  Future<void> abrir(String idCurso) async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(builder: (context) => VerCursoPage(idCurso: idCurso)),
    );
  }
}
