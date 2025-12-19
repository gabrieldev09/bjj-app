import 'package:app/auth/auth.dart';
import 'package:app/dialogs/processando.dialog.dart';
import 'package:app/helpers/abrir_dialogo_confirmacao.helper.dart';
import 'package:app/helpers/splash/abrir_splash.helper.dart';
import 'package:app/models/motivo_solicitacao_exclusao.enum.dart';
import 'package:app/repositories/usuario.repository.dart';
import 'package:app/widgets/botoes/botao.widget.dart';
import 'package:app/widgets/botoes/botao_fechar.widget.dart';
import 'package:app/widgets/card/card.widget.dart';
import 'package:app/widgets/logo/logo.widget.dart';
import 'package:flutter/material.dart';

class ExcluirContaDescricao extends StatefulWidget {
  final MotivoSolicitacaoExclusaoEnum motivo;

  const ExcluirContaDescricao({super.key, required this.motivo});

  @override
  State<ExcluirContaDescricao> createState() => _ExcluirContaDescricaoState();
}

class _ExcluirContaDescricaoState extends State<ExcluirContaDescricao> {
  String _comentario = "";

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
                                      "Gostaria de deixar algum comentário?",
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
                              TextFormField(
                                maxLines: 5,
                                autofocus: false,
                                decoration: InputDecoration(
                                  border: const OutlineInputBorder(),
                                  labelText: "Como o app pode melhorar?",
                                  fillColor: const Color(0xFFFEFEFE),
                                  filled: true,
                                ),
                                style: const TextStyle(
                                  color: Color(0xFF333333),
                                  fontSize: 16,
                                ),
                                onChanged: (value) {
                                  _comentario = value;
                                },
                                autocorrect: true,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                maxLength: 1024,
                              ),
                              const SizedBox(height: 10),
                              BotaoWidget(
                                onPressed: () async {
                                  await _enviarExcluir();
                                },
                                texto: "Enviar e excluir conta",
                                icone: const Icon(Icons.dangerous),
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

  Future<void> _enviarExcluir() async {
    final confirmado = await _confirmacaoFinal();

    if (!confirmado) {
      return;
    }

    final dialogo = ProcessandoDialog.basico(
      state: this,
      textoTitulo: "Excluindo conta...",
    );
    dialogo.show();
    await _excluir();

    if (!mounted) {
      return;
    }
    dialogo.hide();
    _reiniciarApp();
  }

  Future<void> _excluir() async {
    await UsuarioRepository.instance.excluirConta(
      motivo: widget.motivo,
      descricao: _comentario,
    );
    await Auth.instance.signOutSemRemoverTokens();
  }

  Future<void> _reiniciarApp() async {
    await AbrirSplashHelper.of(this).abrir();
  }

  Future<bool> _confirmacaoFinal() async {
    final confirmado = await AbrirDialogoConfirmacaoHelper.of(this).abrir(
      titulo: "Aviso final",
      mensagem:
          "Deseja realmente excluir sua conta?\n"
          "Essa ação não poderá ser desfeita e todos os seus dados serão perdidos.",
      textoBotaoPositivo: "Excluir Minha Conta",
      textoBotaoNegativo: "Cancelar",
      corBotaoPositivo: const Color(0xFFED6A5E),
      corBotaoNegativo: const Color(0xFF4C9458),
      iconeBotaoPositivo: Icons.delete,
      iconeBotaoNegativo: Icons.arrow_back,
    );

    return confirmado;
  }
}
