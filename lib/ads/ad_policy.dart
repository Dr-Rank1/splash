import '../data/economy_config.dart';

/// Why an interstitial was blocked (for tests / telemetry).
enum InterstitialBlock {
  removeAds,
  testMode,
  firstSession,
  earlyStages,
  stagesGap,
  cooldown,
  dailyCap,
  notWinResult,
}

/// Why a rewarded placement was blocked.
enum RewardedBlock {
  testMode,
  dailyCap,
  cooldown,
  removeAdsOptional, // Remove Ads does NOT block rewarded — always allowed
}

/// Snapshot of progress fields AdPolicy needs (pure Dart, no Flutter).
class AdPolicyContext {
  const AdPolicyContext({
    required this.removeAds,
    required this.sessionIndex,
    required this.highestUnlockedLevel,
    required this.totalFlushes,
    required this.lastInterstitialAtMs,
    required this.interstitialAdsToday,
    required this.interstitialDayKey,
    required this.freeCoinsAdsToday,
    required this.freeCoinsDayKey,
    required this.lastFreeCoinsAtMs,
    required this.nowMs,
    required this.todayKey,
    this.testMode = false,
  });

  final bool removeAds;
  final bool testMode;

  /// 0 = first app session after install/reset.
  final int sessionIndex;
  final int highestUnlockedLevel;
  final int totalFlushes;
  final int lastInterstitialAtMs;
  final int interstitialAdsToday;
  final String? interstitialDayKey;
  final int freeCoinsAdsToday;
  final String? freeCoinsDayKey;
  final int lastFreeCoinsAtMs;
  final int nowMs;
  final String todayKey;
}

/// Pure policy for interstitial + rewarded Free Coins caps.
class AdPolicy {
  AdPolicy._();

  /// Interstitials only after a WIN result — never on fail / mid-play.
  static InterstitialBlock? blockInterstitial(
    AdPolicyContext ctx, {
    required bool isWinResult,
  }) {
    if (ctx.testMode) return InterstitialBlock.testMode;
    if (ctx.removeAds) return InterstitialBlock.removeAds;
    if (!isWinResult) return InterstitialBlock.notWinResult;
    if (ctx.sessionIndex <= 0) return InterstitialBlock.firstSession;
    if (ctx.highestUnlockedLevel <= EconomyConfig.adInterstitialMinStage) {
      return InterstitialBlock.earlyStages;
    }
    if (ctx.totalFlushes < EconomyConfig.adInterstitialMinClears) {
      return InterstitialBlock.stagesGap;
    }
    final elapsed = ctx.nowMs - ctx.lastInterstitialAtMs;
    if (ctx.lastInterstitialAtMs > 0 &&
        elapsed < EconomyConfig.adInterstitialCooldownSec * 1000) {
      return InterstitialBlock.cooldown;
    }
    final todayCount = ctx.interstitialDayKey == ctx.todayKey
        ? ctx.interstitialAdsToday
        : 0;
    if (todayCount >= EconomyConfig.adInterstitialDailyCap) {
      return InterstitialBlock.dailyCap;
    }
    return null;
  }

  static bool allowInterstitial(
    AdPolicyContext ctx, {
    required bool isWinResult,
  }) =>
      blockInterstitial(ctx, isWinResult: isWinResult) == null;

  /// Free Coins rewarded: daily cap + cooldown. Remove Ads does not block.
  static RewardedBlock? blockFreeCoins(AdPolicyContext ctx) {
    if (ctx.testMode) return RewardedBlock.testMode;
    final todayCount =
        ctx.freeCoinsDayKey == ctx.todayKey ? ctx.freeCoinsAdsToday : 0;
    if (todayCount >= EconomyConfig.adFreeCoinsDailyCap) {
      return RewardedBlock.dailyCap;
    }
    final elapsed = ctx.nowMs - ctx.lastFreeCoinsAtMs;
    if (ctx.lastFreeCoinsAtMs > 0 &&
        elapsed < EconomyConfig.adFreeCoinsCooldownSec * 1000) {
      return RewardedBlock.cooldown;
    }
    return null;
  }

  static bool allowFreeCoins(AdPolicyContext ctx) =>
      blockFreeCoins(ctx) == null;

  /// Other rewarded placements (2×, revive, hint, scratch) — blocked only in testMode.
  /// Remove Ads buyers still may opt into rewarded.
  static bool allowOptionalRewarded(AdPolicyContext ctx) => !ctx.testMode;
}
