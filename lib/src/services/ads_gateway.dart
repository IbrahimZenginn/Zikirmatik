import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

abstract interface class AdsGateway {
  Future<void> initialize();
  void dispose();
}

class GoogleMobileAdsGateway implements AdsGateway {
  GoogleMobileAdsGateway({this.timeout = const Duration(seconds: 8)});

  final Duration timeout;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    await MobileAds.instance.initialize().timeout(timeout);
    _initialized = true;
  }

  @override
  void dispose() {}
}
