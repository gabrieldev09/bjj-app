import 'dart:io';

import 'package:app/dialogs/processando.dialog.dart';
import 'package:app/helpers/abrir_dialogo_confirmacao.helper.dart';
import 'package:app/helpers/home/abrir_home.helper.dart';
import 'package:app/widgets/botoes/botao.widget.dart';
import 'package:app/widgets/botoes/botao_fechar.widget.dart';
import 'package:app/widgets/card/card.widget.dart';
import 'package:app/widgets/logo/logo.widget.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class GerenciarAssinaturaPage extends StatefulWidget {
  const GerenciarAssinaturaPage({super.key});

  @override
  State<GerenciarAssinaturaPage> createState() =>
      _GerenciarAssinaturaPageState();
}

class _GerenciarAssinaturaPageState extends State<GerenciarAssinaturaPage> {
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
                                "Gerenciar assinatura",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 22,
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
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "Aqui você pode gerenciar a sua assinatura",
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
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
                                    _buildBotaoAtualizarAssinatura(),
                                    const SizedBox(height: 10),
                                    _buildBotaoCancelarAssinatura(),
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
      "Gerenciar assinatura",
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

  Widget _buildBotaoCancelarAssinatura() {
    return BotaoWidget(
      cor: const Color(0xFFED6A5E),
      onPressed: () async {
        await _cancelarAssinatura();
      },
      padding: const EdgeInsets.symmetric(vertical: 10),
      texto: "Cancelar assinatura",
      icone: const Icon(Icons.cancel, color: Colors.white),
    );
  }

  Future<void> _cancelarAssinatura() async {
    await _confirmarCancelamentoAssinatura();
  }

  Widget _buildBotaoAtualizarAssinatura() {
    return BotaoWidget(
      onPressed: () async {
        await _atualizarAssinatura();
      },
      padding: const EdgeInsets.symmetric(vertical: 15),
      texto: "Atualizar assinatura",
      icone: const Icon(Icons.refresh, color: Colors.white),
      cor: const Color(0xFF4C9458),
    );
  }

  Future<void> _atualizarAssinatura() async {
    final dialogo = ProcessandoDialog.basico(
      state: this,
      textoTitulo: "Atualizando assinatura",
    );
    dialogo.show();

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) {
      return;
    }

    dialogo.hide();

    await AbrirHomeHelper.of(this).abrir();
  }

  Future<void> _confirmarCancelamentoAssinatura() async {
    final confirmado = await AbrirDialogoConfirmacaoHelper.of(this).abrir(
      titulo: "Atenção",
      mensagem:
          "Se você cancelar a assinatura, perderá todas as vantagens do app.",
      textoBotaoPositivo: "Perder vantagens",
      textoBotaoNegativo: "Voltar para o app",
      corBotaoPositivo: const Color(0xFFED6A5E),
      corBotaoNegativo: const Color(0xFF4C9458),
      iconeBotaoPositivo: Icons.cancel,
      iconeBotaoNegativo: Icons.arrow_back,
    );

    if (!mounted) {
      return;
    }

    if (!confirmado) {
      return;
    }

    if (Platform.isAndroid) {
      await _abrirGooglePlay();
    }

    if (Platform.isIOS) {
      await _abrirGerenciamentoAssinaturasIos();
    }
  }

  Future<void> _abrirGerenciamentoAssinaturasIos() async {
    final url = Uri.parse('https://apps.apple.com/account/subscriptions');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Não foi possível abrir o gerenciador de assinaturas';
    }
  }

  Future<void> _abrirGooglePlay() async {
    String packageId = "br.com.appcursojiujitsu";
    String skuAssinatura = "plano_anual";

    launchUrl(
      Uri.parse(
        "https://play.google.com/store/account/subscriptions?sku=$skuAssinatura&package=$packageId",
      ),
    );
  }
}
