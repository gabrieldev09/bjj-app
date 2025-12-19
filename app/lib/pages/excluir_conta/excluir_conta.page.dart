import 'package:app/helpers/exclusao_conta/abrir_selecao_motivo_exclusao_conta.helper.dart';
import 'package:app/widgets/botoes/botao.widget.dart';
import 'package:app/widgets/botoes/botao_fechar.widget.dart';
import 'package:app/widgets/card/card.widget.dart';
import 'package:app/widgets/logo/logo.widget.dart';
import 'package:flutter/material.dart';

class ExcluirContaPage extends StatefulWidget {
  const ExcluirContaPage({super.key});

  @override
  State<ExcluirContaPage> createState() => _ExcluirContaPageState();
}

class _ExcluirContaPageState extends State<ExcluirContaPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [_buildTitulo(), _buildBotaoFechar()],
                ),
              ),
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
                                "Atenção",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 22,
                                  color: Color(0xFFCCCCCC),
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
                                        "A exclusão da sua conta é permanente e não pode ser desfeita. Ao excluir sua conta, você perderá todos o seu progresso.",
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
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
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 5),
                                child: Column(
                                  children: [
                                    _buildBotaoVoltar(),
                                    const SizedBox(height: 10),
                                    _buildBotaoContinuar(),
                                  ],
                                ),
                              ),
                            ],
                          ),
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
    );
  }

  Widget _buildTitulo() {
    return Text(
      "Excluir Minha Conta",
      style: const TextStyle(
        color: Color(0xFFCCCCCC),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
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

  Widget _buildBotaoContinuar() {
    return BotaoWidget(
      onPressed: () async {
        await _continuar();
      },
      texto: "Excluir Minha Conta",
      icone: const Icon(Icons.person_off_outlined, color: Colors.white),
    );
  }

  Future<void> _continuar() async {
    await AbrirSelecaoMotivoExclusaoContaHelper.of(this).abrir();
  }

  Widget _buildBotaoVoltar() {
    return BotaoWidget(
      onPressed: () async {
        Navigator.pop(context);
      },
      texto: "Voltar",
      icone: const Icon(Icons.arrow_back, color: Colors.white),
    );
  }
}
