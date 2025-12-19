import 'package:app/widgets/alert_dialog.dart';
import 'package:app/widgets/botoes/botao.widget.dart';
import 'package:flutter/material.dart';

class AbrirDialogoHelper {
  final State state;

  const AbrirDialogoHelper._internal(this.state);

  factory AbrirDialogoHelper.of(State state) {
    return AbrirDialogoHelper._internal(state);
  }

  Future<void> abrir({
    required String titulo,
    required String mensagem,
    required String textoBotao,
  }) async {
    //mostra custom alert dialog material
    await showDialog(
      context: state.context,
      barrierDismissible: false,
      builder:
          (context) => CustomAlertDialog(
            contentPadding: EdgeInsets.zero,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        titulo,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF222222),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          mensagem,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF222222),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: BotaoWidget(
                        onPressed: () {
                          Navigator.pop(state.context);
                        },
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        texto: textoBotao,
                        icone: const Icon(Icons.check, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
    );
  }
}
