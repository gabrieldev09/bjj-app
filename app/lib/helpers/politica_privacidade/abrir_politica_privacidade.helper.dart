import 'package:app/pages/politica_privacidade/politica_privacidade.page.dart';
import 'package:flutter/material.dart';

class AbrirPoliticaPrivacidadeHelper {
  final State state;

  AbrirPoliticaPrivacidadeHelper._internal(this.state);

  factory AbrirPoliticaPrivacidadeHelper.of(State state) {
    return AbrirPoliticaPrivacidadeHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(builder: (context) => const PoliticaPrivacidadePage()),
    );
  }
}
