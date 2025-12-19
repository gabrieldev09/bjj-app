import 'dart:io';

import 'package:app/server.dart';
import 'package:flutter/foundation.dart';

class FcmTokenRepository {
  static final FcmTokenRepository instance = FcmTokenRepository();

  FcmTokenRepository();

  Future<void> registrarNoServidor() async {
    if (Platform.isAndroid) {
      await _registrarAndroid();
      return;
    }
  }

  Future<void> _registrarAndroid() async {
    try {
      String? fcmToken = await getFcmToken();

      if (fcmToken == null) {
        return;
      }

      if (kDebugMode) {
        print("FCM TOKEN: $fcmToken");
      }

      await post(urlFor("/tokens/fcm"), data: {"fcmToken": fcmToken});
    } catch (e) {
      if (kDebugMode) {
        print("Erro ao registrar FCM token no servidor: $e");
      }
    }
  }

  Future<void> removerDoServidor() async {
    try {
      String? fcmToken = await getFcmToken();

      if (fcmToken == null) {
        return;
      }

      await delete(urlFor("/tokens/fcm"));
    } catch (e) {
      if (kDebugMode) {
        print("Erro ao remover FCM token do servidor: $e");
      }
    }
  }
}
