import 'package:app/pages/oferta_assinatura/oferta_assinatura.page.dart';
import 'package:flutter/material.dart';

class AbrirOfertaAssinaturaHelper {
  final State state;

  AbrirOfertaAssinaturaHelper._internal(this.state);

  factory AbrirOfertaAssinaturaHelper.of(State state) {
    return AbrirOfertaAssinaturaHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(
        builder: (context) {
          return OfertaAssinaturaPage();
        },
      ),
    );
  }
}
