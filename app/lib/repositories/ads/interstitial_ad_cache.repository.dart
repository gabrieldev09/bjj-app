import 'dart:async';

import 'package:app/repositories/assinatura/assinatura.repository.dart';
import 'package:app/repositories/firebase_analytics.repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ads.repository.dart';
import 'app_open.repository.dart';

class InterstitialAdCacheRepository {
  static final InterstitialAdCacheRepository instance =
      InterstitialAdCacheRepository._internal();

  final Map<String, List<InterstitialAd>> _cache = {};

  InterstitialAdCacheRepository._internal();

  Future<bool> load({String? adUnitId}) async {
    adUnitId ??= AdsRepository.instance.interstitial;

    if (isAdAvailable(adUnitId)) {
      return true;
    }

    final loadInterstitialAdCompleter = Completer<bool>();
    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        // Called when an ad is successfully received.
        onAdLoaded: (ad) {
          loadInterstitialAdCompleter.complete(true);
          debugPrint('$ad loaded.');
          _addToCache(adUnitId!, ad);
        },
        // Called when an ad request failed.
        onAdFailedToLoad: (LoadAdError error) {
          loadInterstitialAdCompleter.complete(false);
          debugPrint('InterstitialAd failed to load: $error');
        },
      ),
    );
    return loadInterstitialAdCompleter.future;
  }

  Future<bool> showInterstitial({String? adUnitId}) async {
    adUnitId ??= AdsRepository.instance.interstitial;

    if (AssinaturaRepository.instance.assinaturaAtiva) {
      return false;
    }

    if (!AdsRepository.instance.canShowAds()) {
      return false;
    }

    final ad = InterstitialAdCacheRepository.instance.getAndRemove(adUnitId);

    if (ad == null) {
      return false;
    }

    final exibicaoInterstitialAdCompleter = Completer<bool>();
    AppOpenRepository.instance.canShowAppOpenAd = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      // Called when the ad showed the full screen content.
      onAdShowedFullScreenContent: (ad) {},
      // Called when an impression occurs on the ad.
      onAdImpression: (ad) {},

      // Called when the ad failed to show full screen content.
      onAdFailedToShowFullScreenContent: (ad, err) {
        // Dispose the ad here to free resources.
        exibicaoInterstitialAdCompleter.complete(false);
        AppOpenRepository.instance.canShowAppOpenAd =
            AdsRepository.instance.canShowAds();
        ad.dispose();
      },
      // Called when the ad dismissed full screen content.
      onAdDismissedFullScreenContent: (ad) {
        // Dispose the ad here to free resources.
        exibicaoInterstitialAdCompleter.complete(true);
        Future.delayed(const Duration(seconds: 3), () {
          AppOpenRepository.instance.canShowAppOpenAd =
              AdsRepository.instance.canShowAds();
        });
        ad.dispose();
      },
      // Called when a click is recorded for an ad.
      onAdClicked: (ad) {
        FirebaseAnalyticsRepository.instance.logEvent(name: "x_ad_click");
        FirebaseAnalyticsRepository.instance.logEvent(
          name: "x_interstitial_ad_click",
        );
      },
    );

    ad.show();
    return exibicaoInterstitialAdCompleter.future;
  }

  bool isAdAvailable(String adUnitId) {
    final cacheList = _cache[adUnitId];

    if (cacheList == null) {
      return false;
    }

    return cacheList.isNotEmpty;
  }

  void _addToCache(String adUnitId, InterstitialAd ad) {
    if (_cache.containsKey(adUnitId)) {
      _cache[adUnitId]?.add(ad);
    } else {
      _cache[adUnitId] = [ad];
    }
  }

  InterstitialAd? getAndRemove(String adUnitId) {
    final cacheList = _cache[adUnitId];

    if (cacheList == null) {
      return null;
    }

    if (cacheList.isEmpty) {
      return null;
    }

    return cacheList.removeAt(0);
  }
}
