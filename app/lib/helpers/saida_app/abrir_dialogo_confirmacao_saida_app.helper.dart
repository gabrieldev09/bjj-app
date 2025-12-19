import 'package:app/pages/sair_do_app/sair_do_app.page.dart';
import 'package:flutter/material.dart';

class AbrirDialogoConfirmacaoSaidaAppHelper {
  final State state;

  const AbrirDialogoConfirmacaoSaidaAppHelper._internal(this.state);

  factory AbrirDialogoConfirmacaoSaidaAppHelper.of(State state) {
    return AbrirDialogoConfirmacaoSaidaAppHelper._internal(state);
  }

  Future<bool> abrir() async {
    final resultado = await Navigator.push(
      state.context,
      MaterialPageRoute(
        builder: (context) => const SairDoAppPage(),
        settings: const RouteSettings(name: "/sair_do_app"),
      ),
    );

    return resultado ?? false;
  }
}
