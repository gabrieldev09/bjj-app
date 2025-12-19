import 'package:app/repositories/ads/anchored_ad_cache.repository.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdmobAnchoredAdWidget extends StatefulWidget {
  const AdmobAnchoredAdWidget({super.key});

  @override
  State<AdmobAnchoredAdWidget> createState() => _AdmobAnchoredAdWidgetState();
}

class _AdmobAnchoredAdWidgetState extends State<AdmobAnchoredAdWidget> {
  BannerAd? _anchoredAdaptiveAd;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadAd();
  }

  Future<void> _loadAd() async {
    // Get an AnchoredAdaptiveBannerAdSize before loading the ad.
    final AnchoredAdaptiveBannerAdSize? size =
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
            MediaQuery.of(context).size.width.truncate());

    if (size == null) {
      debugPrint('Unable to get height of anchored banner.');
      return;
    }

    final anchoredAdSize =
        AnchoredAdSize.fromAnchoredAdaptiveBannerAdSize(size);
    final loaded =
        await AnchoredAdCacheRepository.instance.load(anchoredAdSize);

    if (!loaded) {
      return;
    }

    if (mounted) {
      setState(() {
        _anchoredAdaptiveAd = AnchoredAdCacheRepository.instance
            .getRemoveAndLoadNextIfNeeded(anchoredAdSize);
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    _anchoredAdaptiveAd?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannerAd = _anchoredAdaptiveAd;

    if (bannerAd == null) {
      return const SizedBox();
    }

    final adSize = bannerAd.size;

    return SizedBox(
      width: adSize.width.toDouble(),
      height: adSize.height.toDouble(),
      child: AdWidget(ad: bannerAd),
    );
  }
}
