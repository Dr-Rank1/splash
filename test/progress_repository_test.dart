import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/services/progress_repository.dart';
import 'package:splash_arcade/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ProgressRepository persists progress, coins, supplies & theme',
      () async {
    SharedPreferences.setMockInitialValues({});
    final repo = ProgressRepository();

    final initial = await repo.load();
    expect(initial.highestUnlockedLevel, 1);
    expect(initial.coins, 30);
    expect(initial.stockOf(SupplyKind.extraTime), 1);

    final updated = initial.copyWith(
      highestUnlockedLevel: 20,
      coins: 125,
      supplies: {
        SupplyKind.extraTime: 3,
        SupplyKind.extraChance: 1,
        SupplyKind.steadyHand: 2,
        SupplyKind.reserveTank: 1,
      },
      starsByLevel: {1: 3, 2: 2, 20: 3},
      autoFlowOnAim: true,
      tiltToAim: true,
      aimScheme: AimScheme.joystick,
      joystickAim: true,
      dailyScratchDate: '2026-12-07',
      equippedHat: CharacterHat.wizardHat,
      equippedStream: StreamStyle.custom,
      customStreamColorValue: 0xFF10B981,
      equippedPet: CompanionPet.rubberDuck,
      unlockedHats: {CharacterHat.stageDefault, CharacterHat.wizardHat},
      unlockedStreams: {StreamStyle.classic, StreamStyle.rainbowPrism},
      unlockedPets: {CompanionPet.none, CompanionPet.rubberDuck},
      unlockedThemes: {
        BathroomTheme.sunnyLoft,
        BathroomTheme.nordicWood,
      },
      earnedAchievements: {AchievementId.sniper, AchievementId.billiardPro},
      blitzBestCount: 6,
      lastAimByLevel: {
        1: [34.0, 0.52],
      },
      realClockSky: true,
      allowPortrait: true,
      dailyStreakCount: 3,
      bossRushBest: 2,
      activeModifiers: {ChallengeModifier.foggyMirror},
      hitsByTarget: {'toilet': 75},
      loadouts: const [
        LoadoutPreset(
          name: 'Kit 1',
          hat: CharacterHat.crown,
          stream: StreamStyle.classic,
          pet: CompanionPet.frog,
          theme: BathroomTheme.sunnyLoft,
        ),
      ],
      selectedTheme: BathroomTheme.zenSpa,
      leftHanded: true,
      hudScale: 1.2,
      seenGadgetTips: {'portal', 'mirror'},
    );
    await repo.save(updated);

    final loaded = await repo.load();
    expect(loaded.highestUnlockedLevel, 20);
    expect(loaded.leftHanded, isTrue);
    expect(loaded.hudScale, 1.2);
    expect(loaded.seenGadgetTips, containsAll(['portal', 'mirror']));
    expect(loaded.coins, 125);
    expect(loaded.stockOf(SupplyKind.extraTime), 3);
    expect(loaded.stockOf(SupplyKind.extraChance), 1);
    expect(loaded.totalStars, 8);
    expect(loaded.autoFlowOnAim, isTrue);
    expect(loaded.tiltToAim, isTrue);
    expect(loaded.joystickAim, isTrue);
    expect(loaded.dailyScratchDate, '2026-12-07');
    expect(loaded.equippedHat, CharacterHat.wizardHat);
    expect(loaded.equippedStream, StreamStyle.custom);
    expect(loaded.customStreamColorValue, 0xFF10B981);
    expect(loaded.equippedPet, CompanionPet.rubberDuck);
    expect(loaded.earnedAchievements, contains(AchievementId.sniper));
    expect(loaded.blitzBestCount, 6);
    expect(loaded.lastAimByLevel[1], [34.0, 0.52]);
    expect(loaded.realClockSky, isTrue);
    expect(loaded.allowPortrait, isTrue);
    expect(loaded.dailyStreakCount, 3);
    expect(loaded.bossRushBest, 2);
    expect(loaded.masteryRankFor(TargetKind.toilet), 'Bronze');
    expect(loaded.loadouts.length, 1);
    expect(loaded.activeModifiers, contains(ChallengeModifier.foggyMirror));

    final afterReset = await repo.resetStatsKeepSettings(loaded);
    expect(afterReset.highestUnlockedLevel, 1);
    expect(afterReset.coins, 30);
    expect(afterReset.autoFlowOnAim, isTrue);
    expect(afterReset.tiltToAim, isTrue);
    expect(afterReset.joystickAim, isTrue);
    expect(afterReset.leftHanded, isTrue);
    expect(afterReset.hudScale, 1.2);
    expect(afterReset.seenGadgetTips, containsAll(['portal', 'mirror']));
    expect(afterReset.dailyScratchDate, isNull);
    expect(afterReset.customStreamColorValue, 0xFF10B981);
  });
}
