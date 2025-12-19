import 'dart:async';
import 'dart:io';

import 'package:app/repositories/assinatura/android/assinatura_android.repository.dart';
import 'package:app/repositories/assinatura/i_assinatura.repository.dart';
import 'package:app/repositories/assinatura/ios/assinatura_ios.repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AssinaturaRepository {
  static final AssinaturaRepository instance = AssinaturaRepository._internal();

  late IAssinaturaRepository _implementation;

  bool get assinaturaAtiva => _implementation.assinaturaAtiva;

  String? get skuAssinaturaAtiva => _implementation.skuAssinaturaAtiva;

  AssinaturaRepository._internal() {
    if (Platform.isAndroid) {
      _implementation = AssinaturaAndroidRepository.instance;
    } else if (Platform.isIOS) {
      _implementation = AssinaturaIOSRepository.instance;
    } else {
      throw Exception("Plataforma não suportada: ${Platform.operatingSystem}");
    }
  }

  Future<void> inicializar() async {
    await _implementation.inicializar();
  }

  Future<void> dispose() async {
    _implementation.dispose();
  }

  Future<void> atualizarAssinatura() async {
    await _implementation.atualizarAssinatura();
  }

  Future<void> assinarPlanoComSku(
    String sku, {
    required ValueChanged<Map<String, dynamic>> onError,
    required ValueChanged<Map<String, dynamic>> onSuccess,
  }) async {
    await _implementation.assinarPlanoComSku(
      sku,
      onError: onError,
      onSuccess: onSuccess,
    );
  }
}
