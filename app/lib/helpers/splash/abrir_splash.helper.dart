import 'package:app/pages/splash/splash.page.dart';
import 'package:flutter/material.dart';

class AbrirSplashHelper {
  final State state;

  AbrirSplashHelper._internal(this.state);

  factory AbrirSplashHelper.of(State state) {
    return AbrirSplashHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.pushAndRemoveUntil(
      state.context,
      MaterialPageRoute(builder: (context) => SplashPage()),
      (route) => false,
    );
  }
}
