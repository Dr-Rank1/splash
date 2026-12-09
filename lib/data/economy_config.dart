/// Central coin costs, supply caps, and reward amounts.
/// Values match the legacy hardcoded economy (no balance changes).
class EconomyConfig {
  EconomyConfig._();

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
  static const int rewardedAdCoins = 25;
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
}
