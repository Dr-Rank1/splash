import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

import '../config/ad_ids.example.dart';
import 'ad_provider.dart';

/// Unity Ads implementation of [AdProvider].
class UnityAdProvider implements AdProvider {
  bool _initialized = false;
  bool _rewardedReady = false;
  bool _interstitialReady = false;

  bool get _mobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  String get _gameId => defaultTargetPlatform == TargetPlatform.iOS
      ? AdIds.unityIosGameId
      : AdIds.unityAndroidGameId;

  String get _rewardedId => defaultTargetPlatform == TargetPlatform.iOS
      ? AdIds.unityRewardedIos
      : AdIds.unityRewardedAndroid;

  String get _interstitialId => defaultTargetPlatform == TargetPlatform.iOS
      ? AdIds.unityInterstitialIos
      : AdIds.unityInterstitialAndroid;

  String get _bannerId => defaultTargetPlatform == TargetPlatform.iOS
      ? AdIds.unityBannerIos
      : AdIds.unityBannerAndroid;

  @override
  Future<void> initialize() async {
    if (!_mobile || _initialized) return;
    try {
      await UnityAds.init(
        gameId: _gameId,
        testMode: AdIds.useTestIds || !kReleaseMode,
        onComplete: () {
          _initialized = true;
          unawaited(loadRewarded());
          unawaited(loadInterstitial());
        },
        onFailed: (_, _) {
          _initialized = false;
        },
      );
    } catch (_) {
      _initialized = false;
    }
  }

  @override
  Future<void> loadRewarded() async {
    if (!_mobile || !_initialized) return;
    try {
      await UnityAds.load(
        placementId: _rewardedId,
        onComplete: (_) => _rewardedReady = true,
        onFailed: (_, _, _) => _rewardedReady = false,
      );
    } catch (_) {
      _rewardedReady = false;
    }
  }

  @override
  Future<void> loadInterstitial() async {
    if (!_mobile || !_initialized) return;
    try {
      await UnityAds.load(
        placementId: _interstitialId,
        onComplete: (_) => _interstitialReady = true,
        onFailed: (_, _, _) => _interstitialReady = false,
      );
    } catch (_) {
      _interstitialReady = false;
    }
  }

  @override
  Future<bool> showRewarded() async {
    if (!_mobile || !_initialized) return false;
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
          unawaited(loadRewarded());
        },
        onSkipped: (_) {
          if (!completer.isCompleted) completer.complete(false);
          unawaited(loadRewarded());
        },
        onFailed: (_, _, _) {
          if (!completer.isCompleted) completer.complete(false);
          unawaited(loadRewarded());
        },
      );
    } catch (_) {
      if (!completer.isCompleted) completer.complete(false);
      unawaited(loadRewarded());
    }
    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () => false,
    );
  }

  @override
  Future<bool> showInterstitial() async {
    if (!_mobile || !_initialized || !_interstitialReady) return false;
    _interstitialReady = false;
    final completer = Completer<bool>();
    try {
      await UnityAds.showVideoAd(
        placementId: _interstitialId,
        onComplete: (_) {
          if (!completer.isCompleted) completer.complete(true);
          unawaited(loadInterstitial());
        },
        onSkipped: (_) {
          if (!completer.isCompleted) completer.complete(true);
          unawaited(loadInterstitial());
        },
        onFailed: (_, _, _) {
          if (!completer.isCompleted) completer.complete(false);
          unawaited(loadInterstitial());
        },
      );
    } catch (_) {
      if (!completer.isCompleted) completer.complete(false);
      unawaited(loadInterstitial());
    }
    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () => false,
    );
  }

  @override
  Widget buildBanner() {
    if (!_mobile || !_initialized) return const SizedBox.shrink();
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

  @override
  void dispose() {}
}
