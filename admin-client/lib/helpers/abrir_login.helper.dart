import 'package:admin/pages/login.page.dart';
import 'package:flutter/material.dart';

class AbrirLoginHelper {
  final State state;

  AbrirLoginHelper._internal(this.state);

  factory AbrirLoginHelper.of(State state) {
    return AbrirLoginHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.pushAndRemoveUntil(
      state.context,
      MaterialPageRoute(builder: (context) => LoginPage()),
      (route) => false,
    );
  }
}
