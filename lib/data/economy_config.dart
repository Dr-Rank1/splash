import '../live/remote_config_service.dart';

/// Central coin costs, supply caps, and reward amounts.
/// Values match the legacy hardcoded economy (no balance changes).
/// Ad frequency and a few tunables can be overridden by [RemoteOverrides].
class EconomyConfig {
  EconomyConfig._();

  static int _remoteInt(String key, int fallback) =>
      RemoteOverrides.active.intFor(key, fallback);

  // --- Supplies (by SupplyKind.id) ---
  static const int supplyExtraTimeCost = 25;
  static const int supplyExtraTimeMaxStock = 5;
  static const int supplyExtraChanceCost = 40;
  static const int supplyExtraChanceMaxStock = 3;
  static const int supplySteadyHandCost = 30;
  static const int supplySteadyHandMaxStock = 5;
  static const int supplyReserveTankCost = 25;
  static const int supplyReserveTankMaxStock = 5;

  static int supplyCostById(String id) => switch (id) {
        'extra_time' => supplyExtraTimeCost,
        'extra_chance' => supplyExtraChanceCost,
        'steady_hand' => supplySteadyHandCost,
        'reserve_tank' => supplyReserveTankCost,
        _ => 0,
      };

  static int supplyMaxStockById(String id) => switch (id) {
        'extra_time' => supplyExtraTimeMaxStock,
        'extra_chance' => supplyExtraChanceMaxStock,
        'steady_hand' => supplySteadyHandMaxStock,
        'reserve_tank' => supplyReserveTankMaxStock,
        _ => 0,
      };

  // --- Hats (by CharacterHat.id) ---
  static int hatCostById(String id) => switch (id) {
        'default' => 0,
        'propeller' => 35,
        'duck_hat' => 40,
        'wizard' => 50,
        'diver' => 55,
        'crown' => 70,
        'cowboy' => 45,
        'party' => 38,
        'snorkel' => 52,
        'flower' => 48,
        _ => 0,
      };

  // --- Streams ---
  static int streamCostById(String id) => switch (id) {
        'classic' => 0,
        'soda' => 30,
        'frost' => 35,
        'stardust' => 45,
        'champagne' => 55,
        'rainbow' => 65,
        'custom' => 40,
        'lava' => 50,
        'mint' => 32,
        'neon' => 60,
        _ => 0,
      };

  // --- Pets ---
  static int petCostById(String id) => switch (id) {
        'none' => 0,
        'duck' => 25,
        'frog' => 40,
        'crab' => 50,
        'cat' => 60,
        'penguin' => 45,
        'otter' => 55,
        'pigeon' => 28,
        _ => 0,
      };

  // --- Themes (BathroomTheme.id) ---
  static int themeCostById(String id) => switch (id) {
        'auto' || 'sunny' || 'spa' || 'pastel' || 'moonlight' => 0,
        'nordic' => 25,
        'matcha' => 25,
        'citrus' => 30,
        'blueprint' => 35,
        'coral' => 32,
        'noir' => 35,
        _ => 0,
      };

  // --- Rewards ---
  static const int rewardedAdCoinsDefault = 25;
  static int get rewardedAdCoins =>
      _remoteInt('rewarded_ad_coins', rewardedAdCoinsDefault);
  static const int scratchCoins20 = 20;
  static const int scratchCoins35 = 35;
  static const int scratchJackpotCoins = 50;
  static const int scratchPackBonusCoins = 10;

  static int achievementRewardById(String id) => switch (id) {
        'sniper' || 'billiard' || 'gentleman' || 'combo25' => 15,
        'stealth' || 'blitz' || 'daily' => 20,
        'champion' => 25,
        _ => 0,
      };

  // --- Player XP / Level (curve: level N needs xpBase + xpPerLevel * N) ---
  static const int xpBase = 100;
  static const int xpPerLevel = 40;
  static const int xpLevelCap = 99;
  static const int xpPerStar = 12;
  static const int xpPerBullseye = 2;
  static const int xpPerComboTier = 8;
  static const int xpPerModeClear = 20;
  static const int xpBlitzBonus = 15;
  static const int xpDailyBonus = 18;
  static const int xpBossBonus = 22;
  static const int xpMissionClaim = 25;
  static const int xpAwardCapPerClear = 400;

  /// Coins granted on every level-up.
  static const int levelUpCoins = 15;

  /// Supply granted every N levels (`SupplyKind.id`).
  static const int levelUpSupplyEvery = 5;
  static const String levelUpSupplyId = 'extra_time';

  /// Cosmetic unlock levels (hat / stream / pet cycling by index).
  static const List<int> levelUpCosmeticLevels = [10, 20, 30];

  // --- Missions ---
  static const int dailyMissionCount = 3;
  static const int weeklyMissionCount = 3;
  static const int missionClaimCoinsDaily = 20;
  static const int missionClaimCoinsWeekly = 45;
  static const int missionRerollCoinCost = 15;

  // --- Daily login calendar (7-day cycle) ---
  static const int loginCycleDays = 7;
  static const List<int> loginDayCoins = [10, 15, 20, 25, 30, 40, 80];
  static const int loginDay7FreezeGrant = 1;
  static const int loginFreezePurchaseCost = 50;
  static const int loginDay7SupplyCount = 1;
  static const String loginDay7SupplyId = 'extra_chance';

  // --- Side quests ---
  static const int sideQuestCoins = 12;
  static const int sideQuestsPerStage = 3;

  // --- Hint ---
  static const int hintCoinCostDefault = 15;
  static int get hintCoinCost =>
      _remoteInt('hint_coin_cost', hintCoinCostDefault);

  // --- Chapter chests (also mirrored for map UI) ---
  static const int chapterChestMidStars = 9;
  static const int chapterChestFullStars = 18;
  static const int chapterChestMidCoins = 40;
  static const int chapterChestFullCoins = 80;
  static const int heatCoinBonusPercent = 30;

  // --- Ads frequency / caps (Remote Config overridable) ---
  /// Stages 1–5 never show interstitials (highestUnlocked ≤ this).
  static const int adInterstitialMinStage = 5;

  /// Minimum lifetime clears before first interstitial.
  static const int adInterstitialMinClears = 3;

  static const int adInterstitialCooldownSecDefault = 120;
  static int get adInterstitialCooldownSec =>
      _remoteInt('ad_interstitial_cooldown_sec', adInterstitialCooldownSecDefault);

  static const int adInterstitialDailyCapDefault = 8;
  static int get adInterstitialDailyCap =>
      _remoteInt('ad_interstitial_daily_cap', adInterstitialDailyCapDefault);

  static const int adFreeCoinsDailyCapDefault = 5;
  static int get adFreeCoinsDailyCap =>
      _remoteInt('ad_free_coins_daily_cap', adFreeCoinsDailyCapDefault);

  static const int adFreeCoinsCooldownSecDefault = 180;
  static int get adFreeCoinsCooldownSec =>
      _remoteInt('ad_free_coins_cooldown_sec', adFreeCoinsCooldownSecDefault);

  // --- IAP coin packs (soft currency grants) ---
  static const int iapCoinsSmall = 200;
  static const int iapCoinsMedium = 600;
  static const int iapCoinsLarge = 1500;

  /// Starter pack contents.
  static const int starterPackCoins = 150;
  static const String starterPackHatId = 'crown';
  static const int starterPackSupplyCount = 2;
  static const String starterPackSupplyId = 'extra_time';

  /// Offer window after clearing stage 6 (ms).
  static const int starterPackOfferAfterStage = 6;
  static const int starterPackOfferWindowMs = 48 * 60 * 60 * 1000;
}
