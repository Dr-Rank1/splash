import '../config/iap_products.dart';
import '../data/economy_config.dart';
import '../models/game_models.dart';

/// Purchase lifecycle for UI / tests.
enum IapPurchasePhase { idle, pending, purchased, error, restored }

/// Applies store purchases onto [PlayerProgress] (idempotent where possible).
class IapEntitlements {
  IapEntitlements._();

  static PlayerProgress applyProduct(
    PlayerProgress progress,
    String productId,
  ) {
    if (productId == IapProducts.removeAds) {
      return progress.copyWith(removeAds: true);
    }
    if (productId == IapProducts.starterPack) {
      if (progress.starterPackPurchased) return progress;
      final supplies = {...progress.supplies};
      final kind = SupplyKind.values
          .where((k) => k.id == EconomyConfig.starterPackSupplyId)
          .firstOrNull;
      if (kind != null) {
        supplies[kind] = ((supplies[kind] ?? 0) +
                EconomyConfig.starterPackSupplyCount)
            .clamp(0, kind.maxStock);
      }
      final hats = {...progress.unlockedHats};
      final hat = CharacterHat.values
          .where((h) => h.id == EconomyConfig.starterPackHatId)
          .firstOrNull;
      if (hat != null) hats.add(hat);
      return progress.copyWith(
        starterPackPurchased: true,
        coins: (progress.coins + EconomyConfig.starterPackCoins).clamp(0, 99999),
        supplies: supplies,
        unlockedHats: hats,
      );
    }
    if (productId == IapProducts.coinsSmall) {
      return progress.copyWith(
        coins: (progress.coins + EconomyConfig.iapCoinsSmall).clamp(0, 99999),
      );
    }
    if (productId == IapProducts.coinsMedium) {
      return progress.copyWith(
        coins: (progress.coins + EconomyConfig.iapCoinsMedium).clamp(0, 99999),
      );
    }
    if (productId == IapProducts.coinsLarge) {
      return progress.copyWith(
        coins: (progress.coins + EconomyConfig.iapCoinsLarge).clamp(0, 99999),
      );
    }
    return progress;
  }

  /// Starter pack offer visible after stage 6 for 48h.
  static bool starterPackOfferVisible(PlayerProgress p, {int? nowMs}) {
    if (p.starterPackPurchased) return false;
    if (p.highestUnlockedLevel < EconomyConfig.starterPackOfferAfterStage) {
      return false;
    }
    final offered = p.starterPackOfferedAtMs;
    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    if (offered == null) return true;
    return now - offered <= EconomyConfig.starterPackOfferWindowMs;
  }

  static int starterPackRemainingMs(PlayerProgress p, {int? nowMs}) {
    final offered = p.starterPackOfferedAtMs;
    if (offered == null) return EconomyConfig.starterPackOfferWindowMs;
    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final left = EconomyConfig.starterPackOfferWindowMs - (now - offered);
    return left.clamp(0, EconomyConfig.starterPackOfferWindowMs);
  }
}
