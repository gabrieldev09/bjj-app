import 'package:app/pages/resultado_pesquisa/resultado_pesquisa.page.dart';
import 'package:flutter/material.dart';

class AbrirResultadoPesquisaHelper {
  final State state;

  AbrirResultadoPesquisaHelper._internal(this.state);

  factory AbrirResultadoPesquisaHelper.of(State state) {
    return AbrirResultadoPesquisaHelper._internal(state);
  }

  Future<void> abrir({required String termo}) async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(
        builder: (context) => ResultadoPesquisaPage(termo: termo),
      ),
    );
  }
}
