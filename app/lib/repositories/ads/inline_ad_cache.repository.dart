import 'dart:async';

import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/firebase_analytics.repository.dart';
import 'package:app/utils/circular_list.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class InlineAdCacheRepository {
  static final InlineAdCacheRepository instance =
      InlineAdCacheRepository._internal();

  final Map<InlineAdSize, List<(BannerAd, AdSize)>> _cache = {};
  CircularList<String> _adUnitPool = CircularList([]);

  InlineAdCacheRepository._internal();

  Future<void> inicializar() async {
    _adUnitPool = CircularList(AdsRepository.instance.poolInlineAdaptive);
  }

  Future<bool> load(InlineAdSize inlineAdSize) async {
    if (isAdAvailable(inlineAdSize)) {
      return true;
    }

    final bannerAdLoadCompleter = Completer<bool>();

    final size = AdSize.getCurrentOrientationInlineAdaptiveBannerAdSize(
      inlineAdSize.width,
    );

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
            name: "x_inline_ad_click",
          );
        },
        onAdLoaded: (Ad ad) async {
          debugPrint('Inline adaptive banner loaded: ${ad.responseInfo}');

          if (ad is BannerAd) {
            // After the ad is loaded, get the platform ad size and use it to
            // update the height of the container. This is necessary because the
            // height can change after the ad is loaded.
            final AdSize? size = await ad.getPlatformAdSize();
            if (size == null) {
              debugPrint('Error: getPlatformAdSize() returned null for $ad');
              ad.dispose();
              bannerAdLoadCompleter.complete(false);
              return;
            }

            if (bannerAdLoadCompleter.isCompleted) {
              return;
            }

            bannerAdLoadCompleter.complete(true);
            _addToCache(inlineAdSize, ad, size);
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

  bool isAdAvailable(InlineAdSize inlineAdSize) {
    final cacheList = _cache[inlineAdSize];

    if (cacheList == null) {
      return false;
    }

    return cacheList.isNotEmpty;
  }

  void _addToCache(
    InlineAdSize inlineAdSize,
    BannerAd ad,
    AdSize platformSize,
  ) {
    if (_cache.containsKey(inlineAdSize)) {
      _cache[inlineAdSize]?.add((ad, platformSize));
    } else {
      _cache[inlineAdSize] = [(ad, platformSize)];
    }
  }

  (BannerAd, AdSize)? getRemoveAndLoadNextIfNeeded(InlineAdSize inlineAdSize) {
    final cacheList = _cache[inlineAdSize];

    if (cacheList == null) {
      load(inlineAdSize);
      return null;
    }

    if (cacheList.isEmpty) {
      load(inlineAdSize);
      return null;
    }

    final resultado = cacheList.removeAt(0);

    if (cacheList.length < _adUnitPool.size) {
      for (var i = cacheList.length; i < _adUnitPool.size; i++) {
        load(inlineAdSize);
      }
    }

    return resultado;
  }
}

class InlineAdSize {
  final int width;
  final int height;

  InlineAdSize(this.width, this.height);

  factory InlineAdSize.fromAdSize(AdSize size) {
    return InlineAdSize(size.width, size.height);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InlineAdSize &&
          runtimeType == other.runtimeType &&
          width == other.width &&
          height == other.height;

  @override
  int get hashCode => width.hashCode ^ height.hashCode;
}
