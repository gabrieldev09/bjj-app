import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/ads/interstitial_ad_cache.repository.dart';
import 'package:app/repositories/ads/rewarded_ad_cache.repository.dart';
import 'package:flutter/material.dart';

class NavigationObserver extends RouteObserver<PageRoute<dynamic>> {
  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);

    if (AdsRepository.instance.inicializado) {
      if (AdsRepository.instance.canShowAds()) {
        if (!RewardedAdCacheRepository.instance.isAdAvailable()) {
          RewardedAdCacheRepository.instance.load();
        } else {
          InterstitialAdCacheRepository.instance.load();
        }
      }
    }
  }
}
