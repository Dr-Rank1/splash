import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

/// Non-intrusive Unity Ads manager for Splash!
/// - Android Game ID: 6239442
/// - iOS Game ID: 6239443
class AdService {
  AdService({this.testMode = false});

  final bool testMode;

  static const String androidGameId = '6239442';
  static const String iosGameId = '6239443';

  static const String androidRewardedPlacement = 'Rewarded_Android';
  static const String iosRewardedPlacement = 'Rewarded_iOS';
  static const String androidInterstitialPlacement = 'Interstitial_Android';
  static const String iosInterstitialPlacement = 'Interstitial_iOS';
  static const String androidBannerPlacement = 'Banner_Android';
  static const String iosBannerPlacement = 'Banner_iOS';

  bool _initialized = false;
  bool _rewardedReady = false;
  bool _interstitialReady = false;
  int _transitionsSinceAd = 0;

  bool get _isMobileSupported =>
      !testMode &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  String get _gameId =>
      defaultTargetPlatform == TargetPlatform.iOS ? iosGameId : androidGameId;

  String get _rewardedId => defaultTargetPlatform == TargetPlatform.iOS
      ? iosRewardedPlacement
      : androidRewardedPlacement;

  String get _interstitialId => defaultTargetPlatform == TargetPlatform.iOS
      ? iosInterstitialPlacement
      : androidInterstitialPlacement;

  String get _bannerId => defaultTargetPlatform == TargetPlatform.iOS
      ? iosBannerPlacement
      : androidBannerPlacement;

  Future<void> init() async {
    if (!_isMobileSupported || _initialized) return;
    try {
      await UnityAds.init(
        gameId: _gameId,
        testMode: !kReleaseMode,
        onComplete: () {
          _initialized = true;
          _preloadRewarded();
          _preloadInterstitial();
        },
        onFailed: (_, _) {
          _initialized = false;
        },
      );
    } catch (_) {
      // Safe fallback in unsupported test or emulator runtimes
    }
  }

  void _preloadRewarded() {
    if (!_isMobileSupported || !_initialized) return;
    unawaited(
      UnityAds.load(
        placementId: _rewardedId,
        onComplete: (_) => _rewardedReady = true,
        onFailed: (_, _, _) => _rewardedReady = false,
      ),
    );
  }

  void _preloadInterstitial() {
    if (!_isMobileSupported || !_initialized) return;
    unawaited(
      UnityAds.load(
        placementId: _interstitialId,
        onComplete: (_) => _interstitialReady = true,
        onFailed: (_, _, _) => _interstitialReady = false,
      ),
    );
  }

  /// Shows an optional rewarded video ad and returns true only when completed.
  Future<bool> showRewardedAd() async {
    if (!_isMobileSupported || !_initialized) return false;
    if (!_rewardedReady) {
      final loaded = Completer<bool>();
      try {
        await UnityAds.load(
          placementId: _rewardedId,
          onComplete: (_) {
            _rewardedReady = true;
            if (!loaded.isCompleted) loaded.complete(true);
          },
          onFailed: (_, _, _) {
            if (!loaded.isCompleted) loaded.complete(false);
          },
        );
        final ok = await loaded.future.timeout(
          const Duration(seconds: 5),
          onTimeout: () => false,
        );
        if (!ok) return false;
      } catch (_) {
        return false;
      }
    }

    final completer = Completer<bool>();
    _rewardedReady = false;
    try {
      await UnityAds.showVideoAd(
        placementId: _rewardedId,
        onComplete: (_) {
          if (!completer.isCompleted) completer.complete(true);
          _preloadRewarded();
        },
        onSkipped: (_) {
          if (!completer.isCompleted) completer.complete(false);
          _preloadRewarded();
        },
        onFailed: (_, _, _) {
          if (!completer.isCompleted) completer.complete(false);
          _preloadRewarded();
        },
      );
    } catch (_) {
      if (!completer.isCompleted) completer.complete(false);
      _preloadRewarded();
    }
    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () => false,
    );
  }

  /// Gently shows an interstitial once every 3 level advances, never interrupting mid-play.
  Future<void> maybeShowInterstitialOnTransition() async {
    if (!_isMobileSupported || !_initialized) return;
    _transitionsSinceAd++;
    if (_transitionsSinceAd < 3 || !_interstitialReady) return;
    _transitionsSinceAd = 0;
    _interstitialReady = false;
    try {
      await UnityAds.showVideoAd(
        placementId: _interstitialId,
        onComplete: (_) => _preloadInterstitial(),
        onSkipped: (_) => _preloadInterstitial(),
        onFailed: (_, _, _) => _preloadInterstitial(),
      );
    } catch (_) {
      _preloadInterstitial();
    }
  }

  /// Non-obstructive lobby/campaign banner. Returns empty box in tests or desktop.
  Widget buildBannerAd() {
    if (!_isMobileSupported || !_initialized) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: Center(
        child: UnityBannerAd(
          placementId: _bannerId,
          size: BannerSize.standard,
        ),
      ),
    );
  }
}
