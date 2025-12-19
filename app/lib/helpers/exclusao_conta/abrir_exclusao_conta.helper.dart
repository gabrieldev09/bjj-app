import 'package:app/pages/excluir_conta/excluir_conta.page.dart';
import 'package:flutter/material.dart';

class AbrirExclusaoContaHelper {
  final State state;

  AbrirExclusaoContaHelper._internal(this.state);

  factory AbrirExclusaoContaHelper.of(State state) {
    return AbrirExclusaoContaHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(
        builder: (context) => const ExcluirContaPage(),
        settings: const RouteSettings(name: "/excluir_conta"),
      ),
    );
  }
}
