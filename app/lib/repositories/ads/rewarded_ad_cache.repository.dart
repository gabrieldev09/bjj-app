import 'dart:async';

import 'package:app/repositories/ads/app_open.repository.dart';
import 'package:app/repositories/firebase_analytics.repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ads.repository.dart';

class RewardedAdCacheRepository {
  static final RewardedAdCacheRepository instance =
      RewardedAdCacheRepository._internal();

  final Map<String, List<RewardedAd>> _cache = {};

  RewardedAdCacheRepository._internal();

  Future<bool> load({String? adUnitId}) async {
    adUnitId ??= AdsRepository.instance.rewarded;

    if (isAdAvailable(adUnitId: adUnitId)) {
      return true;
    }

    final loadRewardedAdCompleter = Completer<bool>();
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        // Called when an ad is successfully received.
        onAdLoaded: (ad) {
          loadRewardedAdCompleter.complete(true);
          debugPrint('$ad loaded.');
          _addToCache(adUnitId!, ad);
        },
        // Called when an ad request failed.
        onAdFailedToLoad: (LoadAdError error) {
          loadRewardedAdCompleter.complete(false);
          debugPrint('RewardedAd failed to load: $error');
        },
      ),
    );
    return loadRewardedAdCompleter.future;
  }

  bool isAdAvailable({String? adUnitId}) {
    adUnitId ??= AdsRepository.instance.rewarded;

    final cacheList = _cache[adUnitId];

    if (cacheList == null) {
      return false;
    }

    return cacheList.isNotEmpty;
  }

  void _addToCache(String adUnitId, RewardedAd ad) {
    if (_cache.containsKey(adUnitId)) {
      _cache[adUnitId]?.add(ad);
    } else {
      _cache[adUnitId] = [ad];
    }
  }

  Future<bool> showRewarded({String? adUnitId}) async {
    adUnitId ??= AdsRepository.instance.rewarded;

    final exibicaoRewardedAdCompleter = Completer<bool>();
    final ad = RewardedAdCacheRepository.instance.getAndRemove(
      adUnitId: adUnitId,
    );

    if (ad == null) {
      return false;
    }

    bool earned = false;

    AppOpenRepository.instance.canShowAppOpenAd = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      // Called when the ad showed the full screen content.
      onAdShowedFullScreenContent: (ad) {},
      // Called when an impression occurs on the ad.
      onAdImpression: (ad) {},
      // Called when the ad failed to show full screen content.
      onAdFailedToShowFullScreenContent: (ad, err) {
        // Dispose the ad here to free resources.
        exibicaoRewardedAdCompleter.complete(false);
        AppOpenRepository.instance.canShowAppOpenAd =
            AdsRepository.instance.canShowAds();
        ad.dispose();
      },
      // Called when the ad dismissed full screen content.
      onAdDismissedFullScreenContent: (ad) {
        // Dispose the ad here to free resources.
        exibicaoRewardedAdCompleter.complete(earned);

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
          name: "x_rewarded_ad_click",
        );
      },
    );

    ad.show(
      onUserEarnedReward: (ad, reward) {
        earned = true;
      },
    );

    return exibicaoRewardedAdCompleter.future;
  }

  RewardedAd? getAndRemove({String? adUnitId}) {
    adUnitId ??= AdsRepository.instance.rewarded;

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
