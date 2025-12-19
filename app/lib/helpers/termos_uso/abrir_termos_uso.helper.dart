import 'package:app/pages/termos_uso/termos_uso.page.dart';
import 'package:flutter/material.dart';

class AbrirTermosUsoHelper {
  final State state;

  AbrirTermosUsoHelper._internal(this.state);

  factory AbrirTermosUsoHelper.of(State state) {
    return AbrirTermosUsoHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(builder: (context) => const TermosUsoPage()),
    );
  }
}
