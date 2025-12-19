import 'package:app/repositories/ads/inline_ad_cache.repository.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdmobInlineAdWidget extends StatefulWidget {
  final double width;

  const AdmobInlineAdWidget({
    super.key,
    required this.width,
  });

  @override
  State<AdmobInlineAdWidget> createState() => _AdmobInlineAdWidgetState();
}

class _AdmobInlineAdWidgetState extends State<AdmobInlineAdWidget> {
  BannerAd? _inlineAdaptiveAd;
  AdSize? _adSize;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadAd();
  }

  Future<void> _loadAd() async {
    await _inlineAdaptiveAd?.dispose();

    setState(() {
      _inlineAdaptiveAd = null;
      _adSize = null;
    });

    if (!mounted) {
      return;
    }

    // Get an AnchoredAdaptiveBannerAdSize before loading the ad.
    final AdSize size = AdSize.getCurrentOrientationInlineAdaptiveBannerAdSize(
        widget.width.truncate());

    final inlineAdSize = InlineAdSize.fromAdSize(size);
    final loaded = await InlineAdCacheRepository.instance.load(inlineAdSize);

    if (!loaded) {
      return;
    }

    if (mounted) {
      setState(() {
        final result = InlineAdCacheRepository.instance
            .getRemoveAndLoadNextIfNeeded(inlineAdSize);

        if (result == null) {
          _inlineAdaptiveAd = null;
          _adSize = null;
        } else {
          _inlineAdaptiveAd = result.$1;
          _adSize = result.$2;
        }
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    _inlineAdaptiveAd?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannerAd = _inlineAdaptiveAd;

    if (bannerAd == null) {
      return const SizedBox();
    }

    final adSize = _adSize;

    if (adSize == null) {
      return const SizedBox();
    }

    return SizedBox(
      width: adSize.width.toDouble(),
      height: adSize.height.toDouble(),
      child: AdWidget(ad: bannerAd),
    );
  }
}
