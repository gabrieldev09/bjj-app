import 'dart:async';

import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/firebase_analytics.repository.dart';
import 'package:app/utils/circular_list.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AnchoredAdCacheRepository {
  static final AnchoredAdCacheRepository instance =
      AnchoredAdCacheRepository._internal();

  final Map<AnchoredAdSize, List<BannerAd>> _cache = {};
  CircularList<String> _adUnitPool = CircularList([]);

  AnchoredAdCacheRepository._internal();

  Future<void> inicializar() async {
    _adUnitPool = CircularList(AdsRepository.instance.poolAnchoredAdaptive);
  }

  Future<bool> load(AnchoredAdSize anchoredAdSize) async {
    if (isAdAvailable(anchoredAdSize)) {
      return true;
    }

    final bannerAdLoadCompleter = Completer<bool>();

    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      anchoredAdSize.width,
    );

    if (size == null) {
      return false;
    }

    final nextAdUnit = _getNextAdUnit();

    if (nextAdUnit == null) {
      return false;
    }

    final bannerAd = BannerAd(
      size: size,
      adUnitId: nextAdUnit,
      listener: BannerAdListener(
        onAdClicked: (Ad ad) {
          debugPrint('$ad clicked.');
          FirebaseAnalyticsRepository.instance.logEvent(name: "x_ad_click");
          FirebaseAnalyticsRepository.instance.logEvent(
            name: "x_anchored_ad_click",
          );
        },
        onAdLoaded: (Ad ad) {
          if (ad is BannerAd) {
            bannerAdLoadCompleter.complete(true);
            _addToCache(anchoredAdSize, ad);
          } else {
            bannerAdLoadCompleter.complete(false);
          }
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          bannerAdLoadCompleter.complete(false);
          ad.dispose();
          debugPrint('BannerAd failed to load: $error');
        },
        onAdImpression: (Ad ad) {
          debugPrint('$ad impression occurred.');
        },
        onPaidEvent: (ad, valueMicros, precision, currencyCode) {
          debugPrint('BannerAd paid event: $valueMicros');
        },
      ),
      request: const AdRequest(),
    );

    bannerAd.load();

    return bannerAdLoadCompleter.future;
  }

  String? _getNextAdUnit() {
    return _adUnitPool.next();
  }

  bool isAdAvailable(AnchoredAdSize anchoredAdSize) {
    final cacheList = _cache[anchoredAdSize];

    if (cacheList == null) {
      return false;
    }

    return cacheList.isNotEmpty;
  }

  void _addToCache(AnchoredAdSize anchoredAdSize, BannerAd ad) {
    if (_cache.containsKey(anchoredAdSize)) {
      _cache[anchoredAdSize]?.add(ad);
    } else {
      _cache[anchoredAdSize] = [ad];
    }
  }

  BannerAd? getRemoveAndLoadNextIfNeeded(AnchoredAdSize anchoredAdSize) {
    final cacheList = _cache[anchoredAdSize];

    if (cacheList == null) {
      load(anchoredAdSize);
      return null;
    }

    if (cacheList.isEmpty) {
      load(anchoredAdSize);
      return null;
    }

    final resultado = cacheList.removeAt(0);

    if (cacheList.length < _adUnitPool.size) {
      for (var i = cacheList.length; i < _adUnitPool.size; i++) {
        load(anchoredAdSize);
      }
    }

    return resultado;
  }
}

class AnchoredAdSize {
  final int width;
  final int height;

  AnchoredAdSize(this.width, this.height);

  factory AnchoredAdSize.fromAnchoredAdaptiveBannerAdSize(
    AnchoredAdaptiveBannerAdSize size,
  ) {
    return AnchoredAdSize(size.width, size.height);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnchoredAdSize &&
          runtimeType == other.runtimeType &&
          width == other.width &&
          height == other.height;

  @override
  int get hashCode => width.hashCode ^ height.hashCode;
}
