import 'package:app/pages/excluir_conta/excluir_conta_selecao_motivo.page.dart';
import 'package:flutter/material.dart';

class AbrirSelecaoMotivoExclusaoContaHelper {
  final State state;

  const AbrirSelecaoMotivoExclusaoContaHelper._internal(this.state);

  factory AbrirSelecaoMotivoExclusaoContaHelper.of(State state) {
    return AbrirSelecaoMotivoExclusaoContaHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(
        builder: (context) => const ExcluirContaSelecaoMotivoPage(),
        settings: const RouteSettings(name: "/excluir_conta_selecao_motivo"),
      ),
    );
  }
}
