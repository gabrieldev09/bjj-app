import 'package:app/pages/conta/conta.page.dart';
import 'package:flutter/material.dart';

class AbrirContaHelper {
  final State state;

  AbrirContaHelper._internal(this.state);

  factory AbrirContaHelper.of(State state) {
    return AbrirContaHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(builder: (context) => ContaPage()),
    );
  }
}
