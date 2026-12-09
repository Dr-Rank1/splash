import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/ads/ad_policy.dart';
import 'package:splash_arcade/data/economy_config.dart';

AdPolicyContext ctx({
  bool removeAds = false,
  bool testMode = false,
  int sessionIndex = 2,
  int highestUnlockedLevel = 10,
  int totalFlushes = 10,
  int lastInterstitialAtMs = 0,
  int interstitialAdsToday = 0,
  String? interstitialDayKey,
  int freeCoinsAdsToday = 0,
  String? freeCoinsDayKey,
  int lastFreeCoinsAtMs = 0,
  int nowMs = 1_000_000,
  String todayKey = '2026-5-1',
}) {
  return AdPolicyContext(
    removeAds: removeAds,
    testMode: testMode,
    sessionIndex: sessionIndex,
    highestUnlockedLevel: highestUnlockedLevel,
    totalFlushes: totalFlushes,
    lastInterstitialAtMs: lastInterstitialAtMs,
    interstitialAdsToday: interstitialAdsToday,
    interstitialDayKey: interstitialDayKey ?? todayKey,
    freeCoinsAdsToday: freeCoinsAdsToday,
    freeCoinsDayKey: freeCoinsDayKey ?? todayKey,
    lastFreeCoinsAtMs: lastFreeCoinsAtMs,
    nowMs: nowMs,
    todayKey: todayKey,
  );
}

void main() {
  group('AdPolicy interstitial', () {
    test('allows after win when all gates clear', () {
      expect(
        AdPolicy.allowInterstitial(ctx(), isWinResult: true),
        isTrue,
      );
    });

    test('blocks when not a win result', () {
      expect(
        AdPolicy.blockInterstitial(ctx(), isWinResult: false),
        InterstitialBlock.notWinResult,
      );
    });

    test('blocks remove-ads buyers', () {
      expect(
        AdPolicy.blockInterstitial(ctx(removeAds: true), isWinResult: true),
        InterstitialBlock.removeAds,
      );
    });

    test('blocks testMode', () {
      expect(
        AdPolicy.blockInterstitial(ctx(testMode: true), isWinResult: true),
        InterstitialBlock.testMode,
      );
    });

    test('blocks first session', () {
      expect(
        AdPolicy.blockInterstitial(ctx(sessionIndex: 0), isWinResult: true),
        InterstitialBlock.firstSession,
      );
    });

    test('blocks early stages 1–5', () {
      expect(
        AdPolicy.blockInterstitial(
          ctx(highestUnlockedLevel: 5),
          isWinResult: true,
        ),
        InterstitialBlock.earlyStages,
      );
    });

    test('blocks until 3 clears', () {
      expect(
        AdPolicy.blockInterstitial(ctx(totalFlushes: 2), isWinResult: true),
        InterstitialBlock.stagesGap,
      );
    });

    test('blocks cooldown < 120s', () {
      expect(
        AdPolicy.blockInterstitial(
          ctx(
            lastInterstitialAtMs: 1_000_000 - 30_000,
            nowMs: 1_000_000,
          ),
          isWinResult: true,
        ),
        InterstitialBlock.cooldown,
      );
    });

    test('allows after cooldown', () {
      expect(
        AdPolicy.allowInterstitial(
          ctx(
            lastInterstitialAtMs:
                1_000_000 - EconomyConfig.adInterstitialCooldownSec * 1000,
            nowMs: 1_000_000,
          ),
          isWinResult: true,
        ),
        isTrue,
      );
    });

    test('blocks daily cap', () {
      expect(
        AdPolicy.blockInterstitial(
          ctx(interstitialAdsToday: EconomyConfig.adInterstitialDailyCap),
          isWinResult: true,
        ),
        InterstitialBlock.dailyCap,
      );
    });
  });

  group('AdPolicy free coins', () {
    test('allows when under cap', () {
      expect(AdPolicy.allowFreeCoins(ctx()), isTrue);
    });

    test('blocks daily cap of 5', () {
      expect(
        AdPolicy.blockFreeCoins(
          ctx(freeCoinsAdsToday: EconomyConfig.adFreeCoinsDailyCap),
        ),
        RewardedBlock.dailyCap,
      );
    });

    test('blocks 3-minute cooldown', () {
      expect(
        AdPolicy.blockFreeCoins(
          ctx(
            lastFreeCoinsAtMs: 1_000_000 - 60_000,
            nowMs: 1_000_000,
          ),
        ),
        RewardedBlock.cooldown,
      );
    });

    test('remove ads does not block rewarded free coins', () {
      expect(AdPolicy.allowFreeCoins(ctx(removeAds: true)), isTrue);
    });

    test('optional rewarded allowed for remove-ads buyers', () {
      expect(AdPolicy.allowOptionalRewarded(ctx(removeAds: true)), isTrue);
    });

    test('optional rewarded blocked in testMode', () {
      expect(AdPolicy.allowOptionalRewarded(ctx(testMode: true)), isFalse);
    });
  });
}
