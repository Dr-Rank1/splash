import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_ids.example.dart';
import 'ad_provider.dart';

/// AdMob implementation selectable via `--dart-define=AD_PROVIDER=admob`.
class AdMobAdProvider implements AdProvider {
  RewardedAd? _rewarded;
  InterstitialAd? _interstitial;
  BannerAd? _banner;
  bool _initialized = false;

  bool get _mobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  String get _rewardedId => defaultTargetPlatform == TargetPlatform.iOS
      ? AdIds.admobRewardedIos
      : AdIds.admobRewardedAndroid;

  String get _interstitialId => defaultTargetPlatform == TargetPlatform.iOS
      ? AdIds.admobInterstitialIos
      : AdIds.admobInterstitialAndroid;

  String get _bannerId => defaultTargetPlatform == TargetPlatform.iOS
      ? AdIds.admobBannerIos
      : AdIds.admobBannerAndroid;

  @override
  Future<void> initialize() async {
    if (!_mobile || _initialized) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      await loadRewarded();
      await loadInterstitial();
      _loadBanner();
    } catch (_) {
      _initialized = false;
    }
  }

  @override
  Future<void> loadRewarded() async {
    if (!_initialized) return;
    final done = Completer<void>();
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
          if (!done.isCompleted) done.complete();
        },
        onAdFailedToLoad: (_) {
          _rewarded = null;
          if (!done.isCompleted) done.complete();
        },
      ),
    );
    await done.future.timeout(const Duration(seconds: 8), onTimeout: () {});
  }

  @override
  Future<void> loadInterstitial() async {
    if (!_initialized) return;
    final done = Completer<void>();
    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          if (!done.isCompleted) done.complete();
        },
        onAdFailedToLoad: (_) {
          _interstitial = null;
          if (!done.isCompleted) done.complete();
        },
      ),
    );
    await done.future.timeout(const Duration(seconds: 8), onTimeout: () {});
  }

  void _loadBanner() {
    if (!_initialized) return;
    _banner?.dispose();
    final banner = BannerAd(
      adUnitId: _bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          _banner = null;
        },
      ),
    );
    _banner = banner;
    unawaited(banner.load());
  }

  @override
  Future<bool> showRewarded() async {
    final ad = _rewarded;
    if (ad == null) {
      await loadRewarded();
      return false;
    }
    final completer = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _rewarded = null;
        unawaited(loadRewarded());
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _rewarded = null;
        unawaited(loadRewarded());
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    await ad.show(
      onUserEarnedReward: (_, _) {
        earned = true;
      },
    );
    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () => false,
    );
  }

  @override
  Future<bool> showInterstitial() async {
    final ad = _interstitial;
    if (ad == null) {
      await loadInterstitial();
      return false;
    }
    final completer = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _interstitial = null;
        unawaited(loadInterstitial());
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _interstitial = null;
        unawaited(loadInterstitial());
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    await ad.show();
    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () => false,
    );
  }

  @override
  Widget buildBanner() {
    final banner = _banner;
    if (banner == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: banner.size.width.toDouble(),
        height: banner.size.height.toDouble(),
        child: AdWidget(ad: banner),
      ),
    );
  }

  @override
  void dispose() {
    _rewarded?.dispose();
    _interstitial?.dispose();
    _banner?.dispose();
  }
}
