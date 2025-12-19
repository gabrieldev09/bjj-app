import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';


class DeviceInfoRepository {
  static final DeviceInfoRepository instance = DeviceInfoRepository._internal();

  DeviceInfoRepository._internal();

  late AndroidDeviceInfo _androidDeviceInfo;
  late IosDeviceInfo _iosDeviceInfo;

  bool isAndroid7OuInferior = false;

  Future<void> inicializar() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      _androidDeviceInfo = await deviceInfo.androidInfo;
      isAndroid7OuInferior = _androidDeviceInfo.version.sdkInt <= 24;
      return;
    }

    if (Platform.isIOS) {
      _iosDeviceInfo = await deviceInfo.iosInfo;
      return;
    }

    throw UnimplementedError("Plataforma não implementada");
  }

  String get sistemaOperacional {
    if (Platform.isAndroid) {
      return "android";
    }

    if (Platform.isIOS) {
      return "ios";
    }

    throw UnimplementedError("Plataforma não implementada");
  }

  String get versaoSistemaOperacional {
    if (Platform.isAndroid) {
      return _androidDeviceInfo.version.release;
    }

    if (Platform.isIOS) {
      return _iosDeviceInfo.systemVersion;
    }

    throw UnimplementedError("Plataforma não implementada");
  }

  String get fabricanteDispositivo {
    if (Platform.isAndroid) {
      return _androidDeviceInfo.manufacturer;
    }

    if (Platform.isIOS) {
      return "Apple";
    }

    throw UnimplementedError("Plataforma não implementada");
  }

  String get modeloDispositivo {
    if (Platform.isAndroid) {
      return _androidDeviceInfo.model;
    }

    if (Platform.isIOS) {
      return _iosDeviceInfo.model;
    }

    throw UnimplementedError("Plataforma não implementada");
  }

  String get board {
    if (Platform.isAndroid) {
      return _androidDeviceInfo.board;
    }

    if (Platform.isIOS) {
      return _iosDeviceInfo.name;
    }

    throw UnimplementedError("Plataforma não implementada");
  }

  String get produto {
    if (Platform.isAndroid) {
      return _androidDeviceInfo.product;
    }

    if (Platform.isIOS) {
      return _iosDeviceInfo.name;
    }

    throw UnimplementedError("Plataforma não implementada");
  }
}

