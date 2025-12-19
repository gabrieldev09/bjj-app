import 'package:app/auth/auth.dart';
import 'package:app/auth/google.auth.dart';
import 'package:app/dialogs/processando.dialog.dart';
import 'package:app/repositories/usuario.repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

class LoginComGoogleHelper {
  final State state;

  LoginComGoogleHelper.of(this.state);

  Future<bool> login() async {
    var dialog = ProcessandoDialog.basico(
      state: state,
      textoTitulo: "Fazendo login...",
      dismissible: true,
    );
    dialog.show();
    bool upgradeConta = false;

    if (FirebaseAuth.instance.currentUser != null &&
        FirebaseAuth.instance.currentUser!.isAnonymous) {
      upgradeConta = true;
    }

    bool success;
    if (upgradeConta) {
      success =
          await GoogleAuth.instance.upgradeAnonymousAccountToLoginWithGoogle();

      Auth.instance.user = FirebaseAuth.instance.currentUser;
      await _cadastroInicial();
      dialog.hide();
      return true;
    }

    success = await GoogleAuth.instance.loginWithGoogle();

    if (success) {
      Auth.instance.user = FirebaseAuth.instance.currentUser;
      await UsuarioRepository.instance.registrar();
      await _cadastroInicial();
      dialog.hide();
    }
    return success;
  }

  Future<void> _cadastroInicial() async {
    final nome = Auth.instance.getDisplayName();
    final email = Auth.instance.getEmail();

    await UsuarioRepository.instance.cadastroInicial(nome: nome, email: email);
  }
}
