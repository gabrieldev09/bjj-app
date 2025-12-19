import 'package:app/auth/auth.dart';
import 'package:app/dialogs/processando.dialog.dart';
import 'package:app/helpers/home/abrir_home.helper.dart';
import 'package:app/helpers/politica_privacidade/abrir_politica_privacidade.helper.dart';
import 'package:app/helpers/termos_uso/abrir_termos_uso.helper.dart';
import 'package:app/repositories/fcm_token.repository.dart';
import 'package:app/repositories/usuario.repository.dart';
import 'package:app/widgets/botoes/sign_in_with_google_button.widget.dart';
import 'package:app/widgets/logo/logo.widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLogoApp(),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SignInWithGoogleButtonWidget(habilitado: true),
                    ),
                  ],
                ),
                if (Auth.instance.user == null)
                  Column(
                    children: [
                      const SizedBox(height: 15),
                      Text("ou"),
                      const SizedBox(height: 15),
                      Row(
                        children: [Expanded(child: _buildBotaoLoginAnonimo())],
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              bottom: 10,
              left: 25,
              right: 25,
              top: 20,
            ),
            child: Column(
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Ao continuar, você aceita os termos de uso e a política de privacidade deste app.",
                        style: TextStyle(
                          color: Color(0xFFCCCCCC),
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        await AbrirTermosUsoHelper.of(this).abrir();
                      },
                      child: Text(
                        "Termos de uso",
                        style: TextStyle(
                          color: Color(0xFFCCCCCC),
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      "|",
                      style: TextStyle(color: Color(0xFFCCCCCC), fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(width: 10),
                    GestureDetector(
                      onTap: () async {
                        await AbrirPoliticaPrivacidadeHelper.of(this).abrir();
                      },
                      child: Text(
                        "Política de privacidade",
                        style: TextStyle(
                          color: Color(0xFFCCCCCC),
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotaoLoginAnonimo() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
        padding: const EdgeInsets.symmetric(vertical: 20.0),
      ),
      onPressed: () async {
        await _entrarAnonimamente();
      },
      child: const Text(
        "Continuar anonimamente",
        style: TextStyle(fontSize: 18),
      ),
    );
  }

  Future<void> _entrarAnonimamente() async {
    final dialogo = ProcessandoDialog.basico(
      state: this,
      textoTitulo: "Iniciando app...",
    );
    dialogo.show();

    await _registrarNovoUsuarioAnonimo();

    if (!mounted) {
      return;
    }

    FcmTokenRepository.instance.registrarNoServidor();

    if (!mounted) {
      return;
    }

    dialogo.hide();
    await _abrirPaginaInicial();
  }

  Future<void> _abrirPaginaInicial() async {
    await AbrirHomeHelper.of(this).abrir();
  }

  Future<bool> _registrarNovoUsuarioAnonimo() async {
    try {
      final credential = await FirebaseAuth.instance.signInAnonymously();
      Auth.instance.user = credential.user;
      await UsuarioRepository.instance.registrar();

      return true;
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        print(e);
      }
      return false;
    }
  }

  Widget _buildLogoApp() {
    return LogoWidget(size: 250);
  }
}
