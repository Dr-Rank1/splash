import 'package:flutter/material.dart';

import '../ads/ad_policy.dart';
import '../ads/ad_provider.dart';
import '../ads/admob_ad_provider.dart';
import '../ads/unity_ad_provider.dart';
import '../models/game_models.dart';

/// Facade over [AdProvider] with [AdPolicy] gating and preload-after-show.
///
/// Select backend with `--dart-define=AD_PROVIDER=placeholder|unity|admob|noop`
/// (default **placeholder** until real ad credentials are provided).
/// Remote Config can flip this later. All ads no-op when [testMode] is true.
class AdService {
  AdService({
    this.testMode = false,
    AdProvider? provider,
    String? providerId,
  }) : _provider = provider ??
            (testMode
                ? NoopAdProvider()
                : _createProvider(providerId ?? _providerFromDefine()));

  final bool testMode;
  final AdProvider _provider;

  static const String noAdMessage = 'No ad available, try again soon';

  static String _providerFromDefine() =>
      const String.fromEnvironment('AD_PROVIDER', defaultValue: 'placeholder');

  static AdProvider _createProvider(String id) {
    switch (id.toLowerCase()) {
      case 'admob':
        return AdMobAdProvider();
      case 'unity':
        return UnityAdProvider();
      case 'noop':
        return NoopAdProvider();
      case 'placeholder':
      default:
        return PlaceholderAdProvider();
    }
  }

  Future<void> init() => _provider.initialize();

  AdPolicyContext policyContext(PlayerProgress progress, {int? nowMs}) {
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    return AdPolicyContext(
      removeAds: progress.removeAds,
      testMode: testMode,
      sessionIndex: progress.adSessionIndex,
      highestUnlockedLevel: progress.highestUnlockedLevel,
      totalFlushes: progress.totalFlushes,
      lastInterstitialAtMs: progress.lastInterstitialAtMs,
      interstitialAdsToday: progress.interstitialAdsToday,
      interstitialDayKey: progress.interstitialDayKey,
      freeCoinsAdsToday: progress.freeCoinsAdsToday,
      freeCoinsDayKey: progress.freeCoinsDayKey,
      lastFreeCoinsAtMs: progress.lastFreeCoinsAtMs,
      nowMs: nowMs ?? now.millisecondsSinceEpoch,
      todayKey: today,
    );
  }

  /// Optional rewarded (2× coins, revive, hint, scratch). Remove Ads does not block.
  Future<bool> showRewardedAd({PlayerProgress? progress}) async {
    if (testMode) return false;
    final ctx = progress != null ? policyContext(progress) : null;
    if (ctx != null && !AdPolicy.allowOptionalRewarded(ctx)) return false;
    final ok = await _provider.showRewarded();
    return ok;
  }

  /// Free Coins placement with daily cap + cooldown.
  Future<AdRewardedResult> showFreeCoinsAd(PlayerProgress progress) async {
    final ctx = policyContext(progress);
    final block = AdPolicy.blockFreeCoins(ctx);
    if (block != null) {
      return AdRewardedResult.blocked(block);
    }
    final ok = await _provider.showRewarded();
    if (!ok) return const AdRewardedResult.unavailable();
    return const AdRewardedResult.earned();
  }

  /// Interstitial only after a WIN, subject to [AdPolicy].
  Future<AdInterstitialResult> maybeShowInterstitialAfterWin(
    PlayerProgress progress,
  ) async {
    final ctx = policyContext(progress);
    final block = AdPolicy.blockInterstitial(ctx, isWinResult: true);
    if (block != null) {
      return AdInterstitialResult.blocked(block);
    }
    final shown = await _provider.showInterstitial();
    if (!shown) return const AdInterstitialResult.unavailable();
    return const AdInterstitialResult.shown();
  }

  /// Legacy name — only fires when treated as a win transition by callers.
  @Deprecated('Use maybeShowInterstitialAfterWin')
  Future<void> maybeShowInterstitialOnTransition({
    PlayerProgress? progress,
  }) async {
    if (progress == null || testMode) return;
    await maybeShowInterstitialAfterWin(progress);
  }

  Widget buildBannerAd({PlayerProgress? progress}) {
    if (testMode) return const SizedBox.shrink();
    if (progress?.removeAds == true) return const SizedBox.shrink();
    return _provider.buildBanner();
  }

  void dispose() => _provider.dispose();
}

class AdRewardedResult {
  const AdRewardedResult._({
    this.earned = false,
    this.unavailable = false,
    this.block,
  });
  const AdRewardedResult.earned() : this._(earned: true);
  const AdRewardedResult.unavailable() : this._(unavailable: true);
  const AdRewardedResult.blocked(RewardedBlock block) : this._(block: block);

  final bool earned;
  final bool unavailable;
  final RewardedBlock? block;

  String? get userMessage {
    if (earned) return null;
    if (block == RewardedBlock.dailyCap) {
      return 'Daily free-coin ad limit reached. Come back tomorrow!';
    }
    if (block == RewardedBlock.cooldown) {
      return 'Free coins cooling down — try again in a few minutes.';
    }
    return AdService.noAdMessage;
  }
}

class AdInterstitialResult {
  const AdInterstitialResult._({
    this.shown = false,
    this.unavailable = false,
    this.block,
  });
  const AdInterstitialResult.shown() : this._(shown: true);
  const AdInterstitialResult.unavailable() : this._(unavailable: true);
  const AdInterstitialResult.blocked(InterstitialBlock block)
      : this._(block: block);

  final bool shown;
  final bool unavailable;
  final InterstitialBlock? block;
}
