import 'package:app/pages/destaques/ver_destaque.page.dart';
import 'package:flutter/material.dart';

class AbrirVerDestaqueHelper {
  final State state;

  AbrirVerDestaqueHelper._internal(this.state);

  factory AbrirVerDestaqueHelper.of(State state) {
    return AbrirVerDestaqueHelper._internal(state);
  }

  Future<void> abrir({required String idAula}) async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(builder: (context) => VerDestaquePage(idAula: idAula)),
    );
  }
}
