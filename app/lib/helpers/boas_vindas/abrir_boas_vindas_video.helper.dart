import 'package:app/pages/boas_vindas/boas_vindas_video.page.dart';
import 'package:flutter/material.dart';

class AbrirBoasVindasVideoHelper {
  final State state;

  AbrirBoasVindasVideoHelper._internal(this.state);

  factory AbrirBoasVindasVideoHelper.of(State state) {
    return AbrirBoasVindasVideoHelper._internal(state);
  }

  Future<void> abrir() async {
    await Navigator.push(
      state.context,
      MaterialPageRoute(builder: (context) => BoasVindasVideoPage()),
    );
  }
}
