import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/ads_manager.dart';

class AdBannerSlot extends StatefulWidget {
  const AdBannerSlot({super.key, required this.adsManager});

  final AdsManager adsManager;

  @override
  State<AdBannerSlot> createState() => _AdBannerSlotState();
}

class _AdBannerSlotState extends State<AdBannerSlot> {
  BannerAd? _banner;
  double? _lastWidth;
  bool _loading = false;

  String get _testAdUnitId => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => 'ca-app-pub-3940256099942544/2934735716',
    _ => 'ca-app-pub-3940256099942544/6300978111',
  };

  Future<void> _load(double width) async {
    if (_loading || width <= 0 || _lastWidth == width) return;
    _loading = true;
    _lastWidth = width;
    try {
      if (!await widget.adsManager.prepareBanner()) return;
      final size =
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
            width.truncate(),
          );
      if (size == null || !mounted) return;
      final completer = Completer<void>();
      final banner = BannerAd(
        adUnitId: _testAdUnitId,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
            } else {
              _banner?.dispose();
              setState(() => _banner = ad as BannerAd);
            }
            if (!completer.isCompleted) completer.complete();
          },
          onAdFailedToLoad: (ad, _) {
            ad.dispose();
            if (!completer.isCompleted) completer.complete();
          },
        ),
      );
      await banner.load();
      await completer.future.timeout(const Duration(seconds: 10));
    } on Object {
      // Banner yüklenemezse alan sessizce kapalı kalır.
    } finally {
      _loading = false;
    }
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_banner == null) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _load(constraints.maxWidth),
          );
          return const SizedBox.shrink();
        }
        return Semantics(
          label: 'Reklam',
          container: true,
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: Center(
              child: SizedBox(
                width: _banner!.size.width.toDouble(),
                height: _banner!.size.height.toDouble(),
                child: AdWidget(ad: _banner!),
              ),
            ),
          ),
        );
      },
    );
  }
}
