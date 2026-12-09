import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/config/iap_products.dart';
import 'package:splash_arcade/data/economy_config.dart';
import 'package:splash_arcade/iap/iap_entitlements.dart';
import 'package:splash_arcade/iap/iap_service.dart';
import 'package:splash_arcade/iap/iap_store.dart';
import 'package:splash_arcade/models/game_models.dart';

void main() {
  group('IapEntitlements', () {
    test('remove ads is idempotent', () {
      final p = PlayerProgress.initial();
      final once = IapEntitlements.applyProduct(p, IapProducts.removeAds);
      expect(once.removeAds, isTrue);
      final twice =
          IapEntitlements.applyProduct(once, IapProducts.removeAds);
      expect(twice.removeAds, isTrue);
      expect(twice.coins, once.coins);
    });

    test('starter pack grants coins hat supplies once', () {
      final p = PlayerProgress.initial();
      final once = IapEntitlements.applyProduct(p, IapProducts.starterPack);
      expect(once.starterPackPurchased, isTrue);
      expect(once.coins, p.coins + EconomyConfig.starterPackCoins);
      expect(once.unlockedHats.any((h) => h.id == 'crown'), isTrue);
      final twice =
          IapEntitlements.applyProduct(once, IapProducts.starterPack);
      expect(twice.coins, once.coins);
    });

    test('coin packs add soft currency', () {
      final p = PlayerProgress.initial();
      final small =
          IapEntitlements.applyProduct(p, IapProducts.coinsSmall);
      expect(small.coins, p.coins + EconomyConfig.iapCoinsSmall);
    });

    test('starter offer window after stage 6 for 48h', () {
      final early = PlayerProgress.initial().copyWith(highestUnlockedLevel: 5);
      expect(IapEntitlements.starterPackOfferVisible(early), isFalse);

      final ready = PlayerProgress.initial().copyWith(
        highestUnlockedLevel: 7,
        starterPackOfferedAtMs: 1_000_000,
      );
      expect(
        IapEntitlements.starterPackOfferVisible(ready, nowMs: 1_000_000),
        isTrue,
      );
      expect(
        IapEntitlements.starterPackOfferVisible(
          ready,
          nowMs: 1_000_000 + EconomyConfig.starterPackOfferWindowMs + 1,
        ),
        isFalse,
      );
    });
  });

  group('IapService fake store state machine', () {
    test('pending → purchased applies entitlement', () async {
      final store = FakeIapStore();
      final iap = IapService(testMode: true, store: store);
      await iap.init();
      expect(iap.phase, IapPurchasePhase.idle);
      var progress = PlayerProgress.initial();
      progress = await iap.buy(progress, IapProducts.removeAds);
      expect(iap.phase, IapPurchasePhase.purchased);
      expect(progress.removeAds, isTrue);
      expect(store.purchaseLog, [IapProducts.removeAds]);
    });

    test('error phase leaves progress unchanged', () async {
      final store = FakeIapStore(failProductIds: {IapProducts.coinsSmall});
      final iap = IapService(store: store);
      await iap.init();
      final before = PlayerProgress.initial();
      final after = await iap.buy(before, IapProducts.coinsSmall);
      expect(iap.phase, IapPurchasePhase.error);
      expect(after.coins, before.coins);
      expect(iap.lastError, isNotNull);
    });

    test('restore reapplies non-consumables', () async {
      final store = FakeIapStore(ownedNonConsumables: {IapProducts.removeAds});
      final iap = IapService(store: store);
      await iap.init();
      final progress = await iap.restore(PlayerProgress.initial());
      expect(iap.phase, IapPurchasePhase.restored);
      expect(progress.removeAds, isTrue);
    });
  });
}
