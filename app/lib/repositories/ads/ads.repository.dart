import 'dart:io';

import 'package:app/repositories/assinatura/assinatura.repository.dart';
import 'package:app/repositories/firebase_remote_config.repository.dart';

class AdsRepository {
  static final AdsRepository instance = AdsRepository._internal();

  bool _inicializado = false;

  bool get inicializado => _inicializado;

  String get appOpen => _blocosAnuncio['appOpen'];

  String get interstitial => _blocosAnuncio['interstitial'];

  String get rewarded => _blocosAnuncio['rewarded'];

  List<String> get poolInlineAdaptive =>
      _blocosAnuncio['poolInlineAdaptive'].cast<String>().toList();

  List<String> get poolAnchoredAdaptive =>
      _blocosAnuncio['poolAnchoredAdaptive'].cast<String>().toList();

  late Map<String, dynamic> _blocosAnuncio;

  static Map<String, dynamic> get blocosAnuncioPadrao {
    if (Platform.isAndroid) {
      return {
        "appOpen": "ca-app-pub-8520414019978280/2628356664",
        "interstitial": "ca-app-pub-8520414019978280/1666612874",
        "rewarded": "ca-app-pub-8520414019978280/6873324635",
        "poolInlineAdaptive": [
          'ca-app-pub-8520414019978280/9217799831',
          'ca-app-pub-8520414019978280/1315274998',
          'ca-app-pub-8520414019978280/9002193326',
        ],
        "poolAnchoredAdaptive": [
          'ca-app-pub-8520414019978280/9353531200',
          'ca-app-pub-8520414019978280/5560242962',
          'ca-app-pub-8520414019978280/1646447487',
        ],
      };
    } else if (Platform.isIOS) {
      return {
        "appOpen": "ca-app-pub-8520414019978280/1780234889",
        "interstitial": "ca-app-pub-8520414019978280/7759389685",
        "rewarded": "ca-app-pub-8520414019978280/6446308013",
        "poolInlineAdaptive": [
          "ca-app-pub-8520414019978280/8202458414",
          "ca-app-pub-8520414019978280/5133226342",
          "ca-app-pub-8520414019978280/9160101263",
        ],
        "poolAnchoredAdaptive": [
          "ca-app-pub-8520414019978280/6096073782",
          "ca-app-pub-8520414019978280/6889376748",
          "ca-app-pub-8520414019978280/7364019465",
        ],
      };
    } else {
      throw Exception("Plataforma não suportada");
    }
  }

  AdsRepository._internal();

  Future<void> inicializar() async {
    final remoteConfig = FirebaseRemoteConfigRepository.instance;
    _blocosAnuncio = remoteConfig.getJsonMap(
      "blocosAnuncio",
      blocosAnuncioPadrao,
    );
    _inicializado = true;
  }

  bool canShowAds() {
    if (AssinaturaRepository.instance.assinaturaAtiva) {
      return false;
    }

    return true;
  }
}
