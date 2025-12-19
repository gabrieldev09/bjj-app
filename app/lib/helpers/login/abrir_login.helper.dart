import 'package:app/pages/login/login.page.dart';
import 'package:flutter/material.dart';

class AbrirLoginHelper {
  final State state;

  AbrirLoginHelper._internal(this.state);

  factory AbrirLoginHelper.of(State state) {
    return AbrirLoginHelper._internal(state);
  }

  Future<void> abrir({bool limparPilhaNavegacao = true}) async {
    if (limparPilhaNavegacao) {
      await Navigator.pushAndRemoveUntil(
        state.context,
        MaterialPageRoute(builder: (context) => LoginPage()),
        (route) => false,
      );
    } else {
      await Navigator.push(
        state.context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    }
  }
}
