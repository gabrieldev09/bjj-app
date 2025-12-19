import 'dart:convert';

import 'package:app/repositories/ads/ads.repository.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';

class FirebaseRemoteConfigRepository {
  static final FirebaseRemoteConfigRepository instance =
      FirebaseRemoteConfigRepository._internal();

  FirebaseRemoteConfigRepository._internal();

  Future<void> inicializar() async {
    await setDefaults({
      "urlVideoBoasVindas": "https://vimeo.com/1091951797",
      "limiteVideosGratis": 5,
      "blocosAnuncio": jsonEncode(AdsRepository.blocosAnuncioPadrao),
    });

    try {
      fetchAndActivate();
    } catch (e) {
      debugPrint("Falha ao buscar configuração remota");
    }
  }

  Future<void> setDefaults(Map<String, dynamic> defaults) async {
    FirebaseRemoteConfig firebaseRemoteConfig = FirebaseRemoteConfig.instance;
    await firebaseRemoteConfig.setDefaults(defaults);
  }

  Future<void> fetch() async {
    FirebaseRemoteConfig firebaseRemoteConfig = FirebaseRemoteConfig.instance;
    await firebaseRemoteConfig.fetch();
  }

  Future<bool> fetchAndActivate() async {
    FirebaseRemoteConfig firebaseRemoteConfig = FirebaseRemoteConfig.instance;
    return await firebaseRemoteConfig.fetchAndActivate();
  }

  int getInt(String key) {
    FirebaseRemoteConfig firebaseRemoteConfig = FirebaseRemoteConfig.instance;
    return firebaseRemoteConfig.getInt(key);
  }

  String getString(String key) {
    FirebaseRemoteConfig firebaseRemoteConfig = FirebaseRemoteConfig.instance;
    return firebaseRemoteConfig.getString(key);
  }

  T getEnum<T extends Enum>(
    String key, {
    required List<T> values,
    required T defaultValue,
  }) {
    final String value = getString(key);
    return values.firstWhere(
      (element) => element.name == value,
      orElse: () => defaultValue,
    );
  }

  Map<String, dynamic> getJsonMap(
    String key,
    Map<String, dynamic> defaultValues,
  ) {
    try {
      return jsonDecode(getString(key));
    } catch (e) {
      return defaultValues;
    }
  }

  double getDouble(String key) {
    FirebaseRemoteConfig firebaseRemoteConfig = FirebaseRemoteConfig.instance;
    return firebaseRemoteConfig.getDouble(key);
  }

  bool getBoolean(String key) {
    FirebaseRemoteConfig firebaseRemoteConfig = FirebaseRemoteConfig.instance;
    return firebaseRemoteConfig.getBool(key);
  }
}
