import 'dart:async';

import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/firebase_analytics.repository.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AppOpenRepository {
  static final AppOpenRepository instance = AppOpenRepository._internal();

  DateTime? _dataHoraUltimaExibicao;
  AppOpenAd? _appOpenAd;
  DateTime? _lastAppOpenAdLoadTime;
  bool canShowAppOpenAd = false;

  AppOpenRepository._internal();

  bool get isAppOpenAdLoaded => _appOpenAd != null;

  bool intervaloMinimoTempoPassou() {
    if (_dataHoraUltimaExibicao == null) {
      return true;
    }
    final agora = DateTime.now();
    return agora.difference(_dataHoraUltimaExibicao!).inMinutes >= 2;
  }

  Future<bool> loadAppOpenAd() async {
    if (_appOpenAd != null) {
      return false;
    }

    _appOpenAd?.dispose();

    final completer = Completer<bool>();

    AppOpenAd.load(
      adUnitId: AdsRepository.instance.appOpen,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (AppOpenAd ad) {
          _appOpenAd = ad;
          _lastAppOpenAdLoadTime = DateTime.now();
          completer.complete(true);
        },
        onAdFailedToLoad: (LoadAdError error) {
          _appOpenAd = null;
          _lastAppOpenAdLoadTime = null;
          completer.complete(false);
          debugPrint('Falha ao carregar anúncio app open: ${error.code}');
        },
      ),
    );

    return completer.future;
  }

  Future<bool> showAppOpenAd() async {
    if (!canShowAppOpenAd) {
      return false;
    }

    if (!intervaloMinimoTempoPassou()) {
      return false;
    }

    final completer = Completer<bool>();

    final ad = _appOpenAd;

    if (ad == null) {
      loadAppOpenAd();
      return false;
    }

    final agora = DateTime.now();
    final diff = agora.difference(_lastAppOpenAdLoadTime ?? agora).inHours;

    if (diff >= 4) {
      _appOpenAd = null;
      loadAppOpenAd();
      return false;
    }

    _dataHoraUltimaExibicao = DateTime.now();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (AppOpenAd ad) {
        completer.complete(true);
        loadAppOpenAd();
        ad.dispose();
      },
      onAdFailedToShowFullScreenContent: (AppOpenAd ad, AdError error) {
        completer.complete(false);
        _appOpenAd = null;
        _lastAppOpenAdLoadTime = null;
        ad.dispose();
        debugPrint('Falha ao mostrar anúncio app open: ${error.code}');
      },
      onAdShowedFullScreenContent: (AppOpenAd ad) {
        _appOpenAd = null;
        _lastAppOpenAdLoadTime = null;
      },
      onAdClicked: (Ad ad) {
        debugPrint('$ad clicked.');
        FirebaseAnalyticsRepository.instance.logEvent(name: "x_ad_click");
        FirebaseAnalyticsRepository.instance.logEvent(
          name: "x_app_open_ad_click",
        );
      },
      onAdImpression: (Ad ad) {
        debugPrint('$ad impression occurred.');
      },
    );

    ad.onPaidEvent = (ad, valueMicros, precision, currencyCode) {
      debugPrint('App Open Ad paid event: $valueMicros');
    };

    ad.show();
    return completer.future;
  }

  void dispose() {
    _appOpenAd?.dispose();
  }
}
