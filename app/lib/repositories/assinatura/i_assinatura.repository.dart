import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract class IAssinaturaRepository {
  bool get assinaturaAtiva;

  String? get skuAssinaturaAtiva;

  Future<void> inicializar();

  Future<void> dispose();

  Future<void> atualizarAssinatura();

  Future<void> assinarPlanoComSku(
    String sku, {
    required ValueChanged<Map<String, dynamic>> onError,
    required ValueChanged<Map<String, dynamic>> onSuccess,
  });
}
