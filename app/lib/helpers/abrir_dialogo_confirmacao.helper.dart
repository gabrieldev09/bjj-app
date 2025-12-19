import 'package:app/widgets/alert_dialog.dart';
import 'package:app/widgets/botoes/botao.widget.dart';
import 'package:flutter/material.dart';

class AbrirDialogoConfirmacaoHelper {
  final State state;

  const AbrirDialogoConfirmacaoHelper._internal(this.state);

  factory AbrirDialogoConfirmacaoHelper.of(State state) {
    return AbrirDialogoConfirmacaoHelper._internal(state);
  }

  Future<bool> abrir({
    required String titulo,
    required String mensagem,
    required String textoBotaoPositivo,
    bool mostrarIcones = true,
    Color corBotaoPositivo = const Color(0xFF4C9458),
    IconData? iconeBotaoPositivo = Icons.check,
    required String textoBotaoNegativo,
    Color corBotaoNegativo = const Color(0xFFED6A5E),
    IconData? iconeBotaoNegativo = Icons.cancel,
  }) async {
    final resultado = await showDialog(
      context: state.context,
      barrierDismissible: false,
      builder:
          (context) => CustomAlertDialog(
            contentPadding: EdgeInsets.zero,
            content: PopScope(
              canPop: false,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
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
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            mensagem,
                            textAlign: TextAlign.start,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: BotaoWidget(
                            cor: corBotaoPositivo,
                            onPressed: () {
                              Navigator.pop(state.context, true);
                            },
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            texto: textoBotaoPositivo,
                            icone:
                                mostrarIcones
                                    ? Icon(
                                      iconeBotaoPositivo,
                                      color: Colors.white,
                                    )
                                    : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: BotaoWidget(
                            cor: corBotaoNegativo,
                            onPressed: () {
                              Navigator.pop(state.context, false);
                            },
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            texto: textoBotaoNegativo,
                            icone:
                                mostrarIcones
                                    ? Icon(
                                      iconeBotaoNegativo,
                                      color: Colors.white,
                                    )
                                    : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
    );

    return resultado ?? false;
  }
}
