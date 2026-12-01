import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AdService {
  static const _bannerUnitId = 'ca-app-pub-3498282172304822/4223312778';
  // ponytail: static final (not const) — kDebugMode is const bool but
  // ternary const inference varies by toolchain; final is safer here
  static final _interstitialUnitId = kDebugMode
      ? 'ca-app-pub-3938477761986532/1033173712'
      : 'ca-app-pub-3498282172304822/4058469275';

  static bool get isAdFree =>
      Hive.box('prefs').get('ad_free', defaultValue: false) as bool;

  static Future<void> setAdFree({bool value = true}) =>
      Hive.box('prefs').put('ad_free', value);

  // ── 배너 ──────────────────────────────────────────────
  static BannerAd createBanner({
    required VoidCallback onLoaded,
    required VoidCallback onFailed,
  }) {
    return BannerAd(
      adUnitId: _bannerUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          onFailed();
        },
      ),
    );
  }

  // ── 인터스티셜 (세션당 1회: initState에서 1회 로드, show 후 null) ──
  static InterstitialAd? _interstitialAd;

  static void loadInterstitial() {
    if (isAdFree) return;
    InterstitialAd.load(
      adUnitId: _interstitialUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (_) {
          _interstitialAd = null;
          _log('ad_interstitial_failed_to_load');
        },
      ),
    );
  }

  static void showInterstitial({VoidCallback? onDismissed}) {
    if (isAdFree || _interstitialAd == null) {
      onDismissed?.call();
      return;
    }
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _log('ad_interstitial_dismissed');
        onDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _interstitialAd = null;
        _log('ad_interstitial_failed_to_show');
        onDismissed?.call();
      },
    );
    try {
      _interstitialAd!.show();
      _log('ad_interstitial_shown');
    } catch (_) {
      _interstitialAd?.dispose();
      _interstitialAd = null;
      onDismissed?.call();
    }
  }

  static void disposeInterstitial() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }

  static Future<void> _log(String name) async {
    try { await FirebaseAnalytics.instance.logEvent(name: name); } catch (_) {}
  }
}
