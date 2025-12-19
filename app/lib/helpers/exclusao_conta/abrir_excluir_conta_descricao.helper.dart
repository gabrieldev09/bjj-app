import 'package:app/models/motivo_solicitacao_exclusao.enum.dart';
import 'package:app/pages/excluir_conta/excluir_conta_descricao.page.dart';
import 'package:flutter/material.dart';

class AbrirExcluirContaDescricaoHelper {
  final State state;

  const AbrirExcluirContaDescricaoHelper._internal(this.state);

  factory AbrirExcluirContaDescricaoHelper.of(State state) {
    return AbrirExcluirContaDescricaoHelper._internal(state);
  }

  Future<void> abrir({
    required MotivoSolicitacaoExclusaoEnum motivo,
  }) async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(
        builder: (context) => ExcluirContaDescricao(
          motivo: motivo,
        ),
        settings: const RouteSettings(name: "/excluir_conta_descricao"),
      ),
    );
  }
}
