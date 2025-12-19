import 'package:app/widgets/alert_dialog.dart';
import 'package:flutter/material.dart';

class ProcessandoDialog {
  final State state;
  final Titulo titulo;
  final bool dismissible;

  ProcessandoDialog({
    required this.state,
    required this.titulo,
    required this.dismissible,
  });

  factory ProcessandoDialog.basico({
    required State state,
    required String textoTitulo,
    bool dismissible = true,
  }) {
    return ProcessandoDialog(
      state: state,
      titulo: _criarTituloPadrao(texto: textoTitulo),
      dismissible: dismissible,
    );
  }

  static Titulo _criarTituloPadrao({required String texto}) {
    return Titulo(
      texto: Texto(
        texto: texto,
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  void hide() {
    if (!state.mounted) {
      return;
    }

    Navigator.pop(state.context);
  }

  void show() {
    showDialog(
      context: state.context,
      barrierDismissible: dismissible,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, setStateOfDialog) {
            return WillPopScope(
              child: CustomAlertDialog(
                contentPadding: EdgeInsets.all(20),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            titulo.texto.texto,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFCCCCCC),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFFCCCCCC),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              onWillPop: () async {
                return dismissible;
              },
            );
          },
        );
      },
    );
  }
}

class Titulo {
  final Texto texto;

  const Titulo({required this.texto});
}

class Texto {
  final String texto;
  final TextStyle textStyle;

  const Texto({required this.texto, required this.textStyle});
}
