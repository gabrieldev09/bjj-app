import 'dart:async';

import 'package:app/auth/google.auth.dart';
import 'package:app/repositories/fcm_token.repository.dart';
import 'package:app/repositories/usuario.repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Auth {
  static final Auth instance = Auth();

  User? user;

  String getUserId() {
    return user!.uid;
  }

  String? getEmail() {
    return user!.email;
  }

  String? getUserPictureUrl() {
    return user!.photoURL;
  }

  String? getUserPictureUrl512() {
    var pictureUrl = getUserPictureUrl();

    if (pictureUrl == null) {
      return null;
    }

    if (!pictureUrl.endsWith("=s96-c")) {
      return pictureUrl;
    }

    return pictureUrl.replaceAll("=s96-c", "=s512-c");
  }

  String? getPhoneNumber() {
    return user!.phoneNumber;
  }

  String getDisplayName() {
    final usuario = user;

    if (usuario == null) {
      return "-";
    }

    if (isAnonymous()) {
      return "Seu nome";
    }

    return usuario.displayName ?? "Seu nome";
  }

  bool isAnonymous() {
    final usuario = user;

    if (usuario == null) {
      return true;
    }

    return usuario.isAnonymous;
  }

  String getFirstName() {
    if (isAnonymous()) {
      return getDisplayName();
    }

    var displayName = getDisplayName();

    if (displayName.trim().isEmpty) {
      return "";
    }

    if (!displayName.contains(" ")) {
      return displayName;
    }

    var parts = displayName.split(" ");

    if (parts.length > 1) {
      return parts[0];
    }

    return displayName;
  }

  bool signedIn() {
    return user != null;
  }

  Future<void> signOut() async {
    await FcmTokenRepository.instance.removerDoServidor();

    await FirebaseAuth.instance.signOut();
    await GoogleAuth.instance.signOut();

    user = null;
  }

  Future<void> signOutSemRemoverTokens() async {
    await FirebaseAuth.instance.signOut();
    await GoogleAuth.instance.signOut();

    user = null;
  }

  bool userHasPicture() {
    if (FirebaseAuth.instance.currentUser == null) {
      return false;
    }

    if (isAnonymous()) {
      return false;
    }

    final usuario = user;

    if (usuario == null) {
      return false;
    }

    final photoURL = usuario.photoURL;

    if (photoURL == null) {
      return false;
    }

    if (photoURL.isEmpty) {
      return false;
    }

    return true;
  }

  Future<void> signInOrCreateAnonymous() async {
    try {
      user = await _signInOrCreateAnonymous();
      UsuarioRepository.instance.registrar();
    } catch (e) {
      // Propaga erros irrecuperáveis para que a UI ou camada de domínio possa tratá-los.
      rethrow;
    }
  }

  /// Retorna sempre um [User] autenticado.
  /// 1. Se já houver um usuário logado (anônimo ou não), apenas o retorna.
  /// 2. Caso contrário, tenta fazer login anônimo.
  /// 3. Em falha temporária de rede, faz uma nova tentativa após breve espera.
  /// 4. Propaga exceções irrecuperáveis para camadas superiores tratarem.
  Future<User?> _signInOrCreateAnonymous() async {
    final auth = FirebaseAuth.instance;

    // 1️⃣  Já existe sessão válida? Reaproveite-a.
    final current = auth.currentUser;
    if (current != null) return current;

    int retry = 0;
    const maxRetries = 1;

    while (true) {
      try {
        // 2️⃣  signInAnonymously sempre cria a conta se não existir.
        final credential = await auth.signInAnonymously();
        return credential.user;
      } on FirebaseAuthException catch (e) {
        // 3️⃣  Rede instável: tente mais uma vez.
        if (e.code == 'network-request-failed' && retry < maxRetries) {
          retry++;
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }
        // ⚠️  Outros erros são encaminhados para que a UI ou
        // camada de domínio possa exibir feedback apropriado.
        rethrow;
      } catch (e) {
        // Erros não previstos: ainda repropaga para não silenciar falhas.
        rethrow;
      }
    }
  }
}
