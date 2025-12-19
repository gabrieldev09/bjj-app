import 'package:app/pages/boas_vindas/boas_vindas.page.dart';
import 'package:flutter/material.dart';

class AbrirBoasVindasHelper {
  final State state;

  AbrirBoasVindasHelper._internal(this.state);

  factory AbrirBoasVindasHelper.of(State state) {
    return AbrirBoasVindasHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.pushAndRemoveUntil(
      state.context,
      MaterialPageRoute(builder: (context) => BoasVindasPage()),
      (route) => false,
    );
  }
}
