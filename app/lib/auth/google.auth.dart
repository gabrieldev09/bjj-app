import 'dart:async';

import 'package:app/auth/auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuth {
  static final GoogleAuth instance = GoogleAuth();

  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<bool> loginWithGoogleSilently() async {
    GoogleSignInAccount? user = _googleSignIn.currentUser;
    user ??= await _googleSignIn.signInSilently();

    if (user == null) {
      return false;
    }

    if (!await _googleSignIn.isSignedIn()) {
      return false;
    }

    if (_auth.currentUser == null) {
      GoogleSignInAuthentication credentials =
          await _googleSignIn.currentUser!.authentication;
      await _auth.signInWithCredential(GoogleAuthProvider.credential(
          idToken: credentials.idToken, accessToken: credentials.accessToken));
    }

    var success = _auth.currentUser != null;

    if (success) {
      var currentUser = FirebaseAuth.instance.currentUser;
      Auth.instance.user = currentUser;
    }

    return success;
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    //CryptoKeyRepository.instance.clear();
  }

  Future<bool> loginWithGoogle() async {
    GoogleSignInAccount? user = _googleSignIn.currentUser;

    if (user == null) {
      await _googleSignIn.signOut();
      user = await _googleSignIn.signIn();
    }

    if (user == null) {
      return false;
    }

    if (_auth.currentUser == null) {
      GoogleSignInAuthentication credentials =
          await _googleSignIn.currentUser!.authentication;
      await _auth.signInWithCredential(GoogleAuthProvider.credential(
          idToken: credentials.idToken, accessToken: credentials.accessToken));
    }

    var success = _auth.currentUser != null;

    if (success) {
      var currentUser = FirebaseAuth.instance.currentUser;
      Auth.instance.user = currentUser;
    }

    return success;
  }

  Future<bool> upgradeAnonymousAccountToLoginWithGoogle() async {
    if (kDebugMode) {
      print("ID ANONIMO: ${_auth.currentUser!.uid}");
    }
    GoogleSignInAccount? user = await _googleSignIn.signIn();

    if (user == null) {
      return false;
    }

    GoogleSignInAuthentication credentials =
        await _googleSignIn.currentUser!.authentication;
    final credential = GoogleAuthProvider.credential(
        idToken: credentials.idToken, accessToken: credentials.accessToken);

    try {
      final userCredential =
          await _auth.currentUser!.linkWithCredential(credential);

      var success = _auth.currentUser != null;

      if (success) {
        if (kDebugMode) {
          print("ID AUTENTICADO: ${_auth.currentUser!.uid}");
        }
        Auth.instance.user = userCredential.user;

        if (kDebugMode) {
          print("PROMOVENDO CONTA");
        }
      }

      return success;
    } catch (e) {
      if (kDebugMode) {
        print(
            "CONTA JÁ UTILIZADA. FAZENDO LOGIN NA CONTA ANTERIOR: ${_auth.currentUser!.uid}");
      }
      await _auth.signInWithCredential(GoogleAuthProvider.credential(
          idToken: credentials.idToken, accessToken: credentials.accessToken));

      var success = _auth.currentUser != null;

      if (success) {
        var currentUser = FirebaseAuth.instance.currentUser;
        Auth.instance.user = currentUser;
        if (kDebugMode) {
          print("ID AUTENTICADO: ${_auth.currentUser!.uid}");
        }
      }

      return success;
    }
  }
}
