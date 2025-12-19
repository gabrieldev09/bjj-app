import 'package:app/helpers/exclusao_conta/abrir_excluir_conta_descricao.helper.dart';
import 'package:app/models/motivo_solicitacao_exclusao.enum.dart';
import 'package:app/widgets/botoes/botao_fechar.widget.dart';
import 'package:app/widgets/card/card.widget.dart';
import 'package:app/widgets/logo/logo.widget.dart';
import 'package:flutter/material.dart';

class ExcluirContaSelecaoMotivoPage extends StatefulWidget {
  const ExcluirContaSelecaoMotivoPage({super.key});

  @override
  State<ExcluirContaSelecaoMotivoPage> createState() =>
      _ExcluirContaSelecaoMotivoPageState();
}

class _ExcluirContaSelecaoMotivoPageState
    extends State<ExcluirContaSelecaoMotivoPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [_buildTitulo(), _buildBotaoFechar()],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CardWidget(
                        cor: Colors.transparent,
                        border: Border.all(color: Colors.transparent),
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: 20,
                            left: 10,
                            right: 10,
                            bottom: 10,
                          ),
                          child: Column(
                            children: [
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [LogoWidget(size: 120)],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Por que você quer excluir a sua conta?",
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEFEFE),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: const Color(0xFFBBBBBB),
                                          width: 1,
                                        ),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              "Nos ajude a entender o motivo da sua saída. Assim, podemos melhorar o nosso serviço.",
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14,
                                                color: Color(0xFF333333),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 5),
                                    child: Column(
                                      children: [
                                        for (var motivo
                                            in MotivoSolicitacaoExclusaoEnum
                                                .values)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 5,
                                            ),
                                            child: _buildOpcao(motivo),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitulo() {
    return Text(
      "Excluir Minha Conta",
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildBotaoFechar() {
    return BotaoFecharWidget(
      size: 30,
      onPressed: () async {
        Navigator.pop(context);
      },
    );
  }

  Widget _buildOpcao(MotivoSolicitacaoExclusaoEnum motivo) {
    return GestureDetector(
      onTap: () async {
        await _abrirDescricao(motivo);
      },
      child: CardWidget(
        cor: const Color(0xFFEFEFEF),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    motivo.getNome(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    motivo.getDescricao(),
                    style: const TextStyle(
                      fontWeight: FontWeight.normal,
                      color: Color(0xFF555555),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirDescricao(MotivoSolicitacaoExclusaoEnum motivo) async {
    await AbrirExcluirContaDescricaoHelper.of(this).abrir(motivo: motivo);
  }
}
