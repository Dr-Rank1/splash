import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/data/cosmetic_catalog.dart';
import 'package:splash_arcade/data/economy_config.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/theme/app_theme.dart';

void main() {
  group('EconomyConfig preserves legacy values', () {
    test('supply costs and caps', () {
      expect(SupplyKind.extraTime.cost, 25);
      expect(SupplyKind.extraTime.maxStock, 5);
      expect(SupplyKind.extraChance.cost, 40);
      expect(SupplyKind.extraChance.maxStock, 3);
      expect(SupplyKind.steadyHand.cost, 30);
      expect(SupplyKind.reserveTank.cost, 25);
      expect(EconomyConfig.rewardedAdCoins, 25);
    });

    test('legacy cosmetic costs unchanged', () {
      expect(CharacterHat.propellerCap.cost, 35);
      expect(CharacterHat.crown.cost, 70);
      expect(StreamStyle.custom.cost, 40);
      expect(StreamStyle.rainbowPrism.cost, 65);
      expect(CompanionPet.rubberDuck.cost, 25);
      expect(CompanionPet.sleepyCat.cost, 60);
      expect(BathroomTheme.nordicWood.cost, 25);
      expect(BathroomTheme.blueprintPaper.cost, 35);
    });

    test('new cosmetics stay within existing ranges', () {
      for (final h in [
        CharacterHat.cowboyHat,
        CharacterHat.partyCone,
        CharacterHat.snorkelMask,
        CharacterHat.flowerCrown,
      ]) {
        expect(h.cost, inInclusiveRange(35, 70));
      }
      for (final s in [
        StreamStyle.lavaGlow,
        StreamStyle.mintTea,
        StreamStyle.neonPulse,
      ]) {
        expect(s.cost, inInclusiveRange(30, 65));
      }
      for (final p in [
        CompanionPet.penguin,
        CompanionPet.otter,
        CompanionPet.pigeon,
      ]) {
        expect(p.cost, inInclusiveRange(25, 60));
      }
      expect(BathroomTheme.coralReef.cost, inInclusiveRange(25, 35));
      expect(BathroomTheme.inkNoir.cost, inInclusiveRange(25, 35));
    });
  });

  group('featured rotation seeding', () {
    test('same calendar day yields identical offers', () {
      final a = CosmeticCatalog.featuredForDate(DateTime(2026, 3, 9));
      final b = CosmeticCatalog.featuredForDate(DateTime(2026, 3, 9, 23, 59));
      expect(a.length, 3);
      expect(a.map((o) => o.id).toList(), b.map((o) => o.id).toList());
    });

    test('different days can differ', () {
      final a = CosmeticCatalog.featuredForDate(DateTime(2026, 3, 9));
      final b = CosmeticCatalog.featuredForDate(DateTime(2026, 3, 10));
      // Extremely unlikely all three match; assert at least ids sets differ or equal ok if tiny pool.
      expect(a.length, 3);
      expect(b.length, 3);
      expect(
        a.map((o) => o.id).join(','),
        isNot(equals(b.map((o) => o.id).join(','))),
      );
    });
  });

  group('purchase rules', () {
    test('buy unlocks and equips when affordable', () {
      const offer = CosmeticOffer(
        kind: CosmeticKind.hat,
        id: 'propeller',
        rarity: CosmeticRarity.common,
        hat: CharacterHat.propellerCap,
      );
      final start = PlayerProgress.initial().copyWith(coins: 100);
      final next = CosmeticCatalog.purchaseOrEquip(start, offer)!;
      expect(next.coins, 100 - CharacterHat.propellerCap.cost);
      expect(next.unlockedHats.contains(CharacterHat.propellerCap), isTrue);
      expect(next.equippedHat, CharacterHat.propellerCap);
    });

    test('insufficient coins returns null', () {
      const offer = CosmeticOffer(
        kind: CosmeticKind.hat,
        id: 'crown',
        rarity: CosmeticRarity.legendary,
        hat: CharacterHat.crown,
      );
      final start = PlayerProgress.initial().copyWith(coins: 10);
      expect(CosmeticCatalog.purchaseOrEquip(start, offer), isNull);
    });

    test('owned item equips without spending', () {
      const offer = CosmeticOffer(
        kind: CosmeticKind.hat,
        id: 'propeller',
        rarity: CosmeticRarity.common,
        hat: CharacterHat.propellerCap,
      );
      final start = PlayerProgress.initial().copyWith(
        coins: 50,
        unlockedHats: {
          CharacterHat.stageDefault,
          CharacterHat.propellerCap,
        },
      );
      final next = CosmeticCatalog.purchaseOrEquip(start, offer)!;
      expect(next.coins, 50);
      expect(next.equippedHat, CharacterHat.propellerCap);
    });
  });
}
