import 'dart:math' as math;

import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Shop rarity frame tiers.
enum CosmeticRarity { common, rare, epic, legendary }

/// Unified shop/locker catalog entry spanning hats, streams, pets, themes.
enum CosmeticKind { hat, stream, pet, theme }

class CosmeticOffer {
  const CosmeticOffer({
    required this.kind,
    required this.id,
    required this.rarity,
    this.hat,
    this.stream,
    this.pet,
    this.theme,
  });

  final CosmeticKind kind;
  final String id;
  final CosmeticRarity rarity;
  final CharacterHat? hat;
  final StreamStyle? stream;
  final CompanionPet? pet;
  final BathroomTheme? theme;

  int get cost => switch (kind) {
        CosmeticKind.hat => hat!.cost,
        CosmeticKind.stream => stream!.cost,
        CosmeticKind.pet => pet!.cost,
        CosmeticKind.theme => theme!.cost,
      };

  bool get isFree => cost <= 0;
}

/// Rarity maps, featured daily rotation, and purchase helpers.
class CosmeticCatalog {
  CosmeticCatalog._();

  static CosmeticRarity rarityForHat(CharacterHat hat) => switch (hat) {
        CharacterHat.stageDefault => CosmeticRarity.common,
        CharacterHat.propellerCap || CharacterHat.partyCone =>
          CosmeticRarity.common,
        CharacterHat.duckFloat ||
        CharacterHat.cowboyHat ||
        CharacterHat.flowerCrown =>
          CosmeticRarity.rare,
        CharacterHat.wizardHat ||
        CharacterHat.diverHelmet ||
        CharacterHat.snorkelMask =>
          CosmeticRarity.epic,
        CharacterHat.crown => CosmeticRarity.legendary,
      };

  static CosmeticRarity rarityForStream(StreamStyle style) => switch (style) {
        StreamStyle.classic ||
        StreamStyle.sparklingSoda ||
        StreamStyle.mintTea =>
          CosmeticRarity.common,
        StreamStyle.frostSlush ||
        StreamStyle.custom ||
        StreamStyle.stardust =>
          CosmeticRarity.rare,
        StreamStyle.goldenChampagne || StreamStyle.lavaGlow =>
          CosmeticRarity.epic,
        StreamStyle.rainbowPrism || StreamStyle.neonPulse =>
          CosmeticRarity.legendary,
      };

  static CosmeticRarity rarityForPet(CompanionPet pet) => switch (pet) {
        CompanionPet.none ||
        CompanionPet.rubberDuck ||
        CompanionPet.pigeon =>
          CosmeticRarity.common,
        CompanionPet.frog || CompanionPet.penguin => CosmeticRarity.rare,
        CompanionPet.crab || CompanionPet.otter => CosmeticRarity.epic,
        CompanionPet.sleepyCat => CosmeticRarity.legendary,
      };

  static CosmeticRarity rarityForTheme(BathroomTheme theme) => switch (theme) {
        BathroomTheme.autoChapter ||
        BathroomTheme.sunnyLoft ||
        BathroomTheme.zenSpa ||
        BathroomTheme.retroDiner ||
        BathroomTheme.midnightGlow =>
          CosmeticRarity.common,
        BathroomTheme.nordicWood ||
        BathroomTheme.matchaGarden ||
        BathroomTheme.coralReef ||
        BathroomTheme.citrusSorbet =>
          CosmeticRarity.rare,
        BathroomTheme.blueprintPaper || BathroomTheme.inkNoir =>
          CosmeticRarity.epic,
      };

  static List<CosmeticOffer> get allPaidOffers {
    final offers = <CosmeticOffer>[];
    for (final hat in CharacterHat.values) {
      if (hat.cost <= 0) continue;
      offers.add(CosmeticOffer(
        kind: CosmeticKind.hat,
        id: hat.id,
        rarity: rarityForHat(hat),
        hat: hat,
      ));
    }
    for (final stream in StreamStyle.values) {
      if (stream.cost <= 0) continue;
      offers.add(CosmeticOffer(
        kind: CosmeticKind.stream,
        id: stream.id,
        rarity: rarityForStream(stream),
        stream: stream,
      ));
    }
    for (final pet in CompanionPet.values) {
      if (pet.cost <= 0) continue;
      offers.add(CosmeticOffer(
        kind: CosmeticKind.pet,
        id: pet.id,
        rarity: rarityForPet(pet),
        pet: pet,
      ));
    }
    for (final theme in BathroomTheme.values) {
      if (theme.cost <= 0) continue;
      offers.add(CosmeticOffer(
        kind: CosmeticKind.theme,
        id: theme.id,
        rarity: rarityForTheme(theme),
        theme: theme,
      ));
    }
    return offers;
  }

  /// Three daily featured cosmetics, stable for the calendar day.
  static List<CosmeticOffer> featuredForDate(DateTime date) {
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final rng = math.Random(seed);
    final pool = [...allPaidOffers]..shuffle(rng);
    return pool.take(3).toList();
  }

  static DateTime nextFeaturedRollover(DateTime now) {
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return tomorrow;
  }

  static bool isOwned(PlayerProgress p, CosmeticOffer offer) =>
      switch (offer.kind) {
        CosmeticKind.hat => p.unlockedHats.contains(offer.hat),
        CosmeticKind.stream => p.unlockedStreams.contains(offer.stream),
        CosmeticKind.pet => p.unlockedPets.contains(offer.pet),
        CosmeticKind.theme =>
          offer.theme!.isStarterFree || p.unlockedThemes.contains(offer.theme),
      };

  static bool isEquipped(PlayerProgress p, CosmeticOffer offer) =>
      switch (offer.kind) {
        CosmeticKind.hat => p.equippedHat == offer.hat,
        CosmeticKind.stream => p.equippedStream == offer.stream,
        CosmeticKind.pet => p.equippedPet == offer.pet,
        CosmeticKind.theme => p.selectedTheme == offer.theme,
      };

  /// Buy if needed, then equip. Returns null if not affordable.
  static PlayerProgress? purchaseOrEquip(
    PlayerProgress p,
    CosmeticOffer offer,
  ) {
    if (isOwned(p, offer)) {
      return equip(p, offer);
    }
    if (p.coins < offer.cost) return null;
    var next = p.copyWith(coins: p.coins - offer.cost);
    next = unlock(next, offer);
    return equip(next, offer);
  }

  static PlayerProgress unlock(PlayerProgress p, CosmeticOffer offer) {
    return switch (offer.kind) {
      CosmeticKind.hat => p.copyWith(
          unlockedHats: {...p.unlockedHats, offer.hat!},
        ),
      CosmeticKind.stream => p.copyWith(
          unlockedStreams: {...p.unlockedStreams, offer.stream!},
        ),
      CosmeticKind.pet => p.copyWith(
          unlockedPets: {...p.unlockedPets, offer.pet!},
        ),
      CosmeticKind.theme => p.copyWith(
          unlockedThemes: {...p.unlockedThemes, offer.theme!},
        ),
    };
  }

  static PlayerProgress equip(PlayerProgress p, CosmeticOffer offer) {
    return switch (offer.kind) {
      CosmeticKind.hat => p.copyWith(equippedHat: offer.hat),
      CosmeticKind.stream => p.copyWith(equippedStream: offer.stream),
      CosmeticKind.pet => p.copyWith(equippedPet: offer.pet),
      CosmeticKind.theme => p.copyWith(selectedTheme: offer.theme),
    };
  }
}
