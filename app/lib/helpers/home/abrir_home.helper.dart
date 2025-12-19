import 'package:app/pages/home/home.page.dart';
import 'package:flutter/material.dart';

class AbrirHomeHelper {
  final State state;

  AbrirHomeHelper._internal(this.state);

  factory AbrirHomeHelper.of(State state) {
    return AbrirHomeHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.pushAndRemoveUntil(
      state.context,
      MaterialPageRoute(builder: (context) => HomePage()),
      (route) => false,
    );
  }
}
