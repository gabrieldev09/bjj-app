import 'package:app/pages/gerenciar_assinatura/gerenciar_assinatura.page.dart';
import 'package:flutter/material.dart';

class AbrirGerenciarAssinaturaHelper {
  final State state;

  AbrirGerenciarAssinaturaHelper._internal(this.state);

  factory AbrirGerenciarAssinaturaHelper.of(State state) {
    return AbrirGerenciarAssinaturaHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(builder: (context) => const GerenciarAssinaturaPage()),
    );
  }
}
