import 'package:flutter/material.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';
import '../gauntlet/gauntlet_perks.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

extension SplashL10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

typedef _L10nPick = String Function(AppLocalizations l);

extension SplashCalloutL10n on AppLocalizations {
  String callout(CalloutId id, {int? count}) {
    switch (id) {
      case CalloutId.extraTime:
        return calloutExtraTime;
      case CalloutId.reserveTank:
        return calloutReserveTank;
      case CalloutId.steadyAim:
        return calloutSteadyAim;
      case CalloutId.shatter:
        return calloutShatter;
      case CalloutId.bubblePop:
        return calloutBubblePop(count ?? 0);
      case CalloutId.windFlipped:
        return calloutWindFlipped;
      case CalloutId.spongeSaturated:
        return calloutSpongeSaturated;
      case CalloutId.sensorStunned:
        return calloutSensorStunned;
      case CalloutId.coins:
        return calloutCoins(count ?? 0);
      case CalloutId.knock:
        return calloutKnock;
      case CalloutId.lockOpened:
        return calloutLockOpened;
      case CalloutId.meow:
        return calloutMeow;
      case CalloutId.squawk:
        return calloutSquawk;
      case CalloutId.soapDecoy:
        return calloutSoapDecoy;
      case CalloutId.bankBullseye:
        return calloutBankBullseye;
      case CalloutId.stealthSilent:
        return calloutStealthSilent;
      case CalloutId.steamBullseye:
        return calloutSteamBullseye;
      case CalloutId.bullseye:
        return calloutBullseye;
      case CalloutId.bankShot:
        return calloutBankShot;
    }
  }

  static final Map<int, _L10nPick> _levelTitleGetters = {
    1: (l) => l.level_1_title,
    2: (l) => l.level_2_title,
    3: (l) => l.level_3_title,
    4: (l) => l.level_4_title,
    5: (l) => l.level_5_title,
    6: (l) => l.level_6_title,
    7: (l) => l.level_7_title,
    8: (l) => l.level_8_title,
    9: (l) => l.level_9_title,
    10: (l) => l.level_10_title,
    11: (l) => l.level_11_title,
    12: (l) => l.level_12_title,
    13: (l) => l.level_13_title,
    14: (l) => l.level_14_title,
    15: (l) => l.level_15_title,
    16: (l) => l.level_16_title,
    17: (l) => l.level_17_title,
    18: (l) => l.level_18_title,
    19: (l) => l.level_19_title,
    20: (l) => l.level_20_title,
    21: (l) => l.level_21_title,
    22: (l) => l.level_22_title,
    23: (l) => l.level_23_title,
    24: (l) => l.level_24_title,
    25: (l) => l.level_25_title,
    26: (l) => l.level_26_title,
    27: (l) => l.level_27_title,
    28: (l) => l.level_28_title,
    29: (l) => l.level_29_title,
    30: (l) => l.level_30_title,
    31: (l) => l.level_31_title,
    32: (l) => l.level_32_title,
    33: (l) => l.level_33_title,
    34: (l) => l.level_34_title,
    35: (l) => l.level_35_title,
    36: (l) => l.level_36_title,
    37: (l) => l.level_37_title,
    38: (l) => l.level_38_title,
    39: (l) => l.level_39_title,
    40: (l) => l.level_40_title,
    41: (l) => l.level_41_title,
    42: (l) => l.level_42_title,
    43: (l) => l.level_43_title,
    44: (l) => l.level_44_title,
    45: (l) => l.level_45_title,
    46: (l) => l.level_46_title,
    47: (l) => l.level_47_title,
    48: (l) => l.level_48_title,
  };

  static final Map<int, _L10nPick> _levelSubtitleGetters = {
    1: (l) => l.level_1_subtitle,
    2: (l) => l.level_2_subtitle,
    3: (l) => l.level_3_subtitle,
    4: (l) => l.level_4_subtitle,
    5: (l) => l.level_5_subtitle,
    6: (l) => l.level_6_subtitle,
    7: (l) => l.level_7_subtitle,
    8: (l) => l.level_8_subtitle,
    9: (l) => l.level_9_subtitle,
    10: (l) => l.level_10_subtitle,
    11: (l) => l.level_11_subtitle,
    12: (l) => l.level_12_subtitle,
    13: (l) => l.level_13_subtitle,
    14: (l) => l.level_14_subtitle,
    15: (l) => l.level_15_subtitle,
    16: (l) => l.level_16_subtitle,
    17: (l) => l.level_17_subtitle,
    18: (l) => l.level_18_subtitle,
    19: (l) => l.level_19_subtitle,
    20: (l) => l.level_20_subtitle,
    21: (l) => l.level_21_subtitle,
    22: (l) => l.level_22_subtitle,
    23: (l) => l.level_23_subtitle,
    24: (l) => l.level_24_subtitle,
    25: (l) => l.level_25_subtitle,
    26: (l) => l.level_26_subtitle,
    27: (l) => l.level_27_subtitle,
    28: (l) => l.level_28_subtitle,
    29: (l) => l.level_29_subtitle,
    30: (l) => l.level_30_subtitle,
    31: (l) => l.level_31_subtitle,
    32: (l) => l.level_32_subtitle,
    33: (l) => l.level_33_subtitle,
    34: (l) => l.level_34_subtitle,
    35: (l) => l.level_35_subtitle,
    36: (l) => l.level_36_subtitle,
    37: (l) => l.level_37_subtitle,
    38: (l) => l.level_38_subtitle,
    39: (l) => l.level_39_subtitle,
    40: (l) => l.level_40_subtitle,
    41: (l) => l.level_41_subtitle,
    42: (l) => l.level_42_subtitle,
    43: (l) => l.level_43_subtitle,
    44: (l) => l.level_44_subtitle,
    45: (l) => l.level_45_subtitle,
    46: (l) => l.level_46_subtitle,
    47: (l) => l.level_47_subtitle,
    48: (l) => l.level_48_subtitle,
  };

  static final Map<int, _L10nPick> _levelHintGetters = {
    1: (l) => l.level_1_hint,
    2: (l) => l.level_2_hint,
    3: (l) => l.level_3_hint,
    4: (l) => l.level_4_hint,
    5: (l) => l.level_5_hint,
    6: (l) => l.level_6_hint,
    7: (l) => l.level_7_hint,
    8: (l) => l.level_8_hint,
    9: (l) => l.level_9_hint,
    10: (l) => l.level_10_hint,
    11: (l) => l.level_11_hint,
    12: (l) => l.level_12_hint,
    13: (l) => l.level_13_hint,
    14: (l) => l.level_14_hint,
    15: (l) => l.level_15_hint,
    16: (l) => l.level_16_hint,
    17: (l) => l.level_17_hint,
    18: (l) => l.level_18_hint,
    19: (l) => l.level_19_hint,
    20: (l) => l.level_20_hint,
    21: (l) => l.level_21_hint,
    22: (l) => l.level_22_hint,
    23: (l) => l.level_23_hint,
    24: (l) => l.level_24_hint,
    25: (l) => l.level_25_hint,
    26: (l) => l.level_26_hint,
    27: (l) => l.level_27_hint,
    28: (l) => l.level_28_hint,
    29: (l) => l.level_29_hint,
    30: (l) => l.level_30_hint,
    31: (l) => l.level_31_hint,
    32: (l) => l.level_32_hint,
    33: (l) => l.level_33_hint,
    34: (l) => l.level_34_hint,
    35: (l) => l.level_35_hint,
    36: (l) => l.level_36_hint,
    37: (l) => l.level_37_hint,
    38: (l) => l.level_38_hint,
    39: (l) => l.level_39_hint,
    40: (l) => l.level_40_hint,
    41: (l) => l.level_41_hint,
    42: (l) => l.level_42_hint,
    43: (l) => l.level_43_hint,
    44: (l) => l.level_44_hint,
    45: (l) => l.level_45_hint,
    46: (l) => l.level_46_hint,
    47: (l) => l.level_47_hint,
    48: (l) => l.level_48_hint,
  };

  static final Map<int, _L10nPick> _worldLabelGetters = {
    1: (l) => l.world01,
    2: (l) => l.world02,
    3: (l) => l.world03,
    4: (l) => l.world04,
    5: (l) => l.world05,
    6: (l) => l.world06,
    7: (l) => l.world07,
    8: (l) => l.world08,
    9: (l) => l.world09,
    10: (l) => l.world10,
    11: (l) => l.world11,
    12: (l) => l.world12,
    13: (l) => l.world13,
    14: (l) => l.world14,
    15: (l) => l.world15,
    16: (l) => l.world16,
    17: (l) => l.world17,
    18: (l) => l.world18,
    19: (l) => l.world19,
    20: (l) => l.world20,
    21: (l) => l.world21,
    22: (l) => l.world22,
    23: (l) => l.world23,
    24: (l) => l.world24,
    25: (l) => l.world25,
    26: (l) => l.world26,
    27: (l) => l.world27,
    28: (l) => l.world28,
    29: (l) => l.world29,
    30: (l) => l.world30,
    31: (l) => l.world31,
    32: (l) => l.world32,
    33: (l) => l.world33,
    34: (l) => l.world34,
    35: (l) => l.world35,
    36: (l) => l.world36,
    37: (l) => l.world37,
    38: (l) => l.world38,
    39: (l) => l.world39,
    40: (l) => l.world40,
    41: (l) => l.world41,
    42: (l) => l.world42,
    43: (l) => l.world43,
    44: (l) => l.world44,
    45: (l) => l.world45,
    46: (l) => l.world46,
    47: (l) => l.world47,
    48: (l) => l.world48,
  };

  String levelTitle(int index) =>
      _levelTitleGetters[index]?.call(this) ?? 'Level $index';

  String levelSubtitle(int index) =>
      _levelSubtitleGetters[index]?.call(this) ?? '';

  String levelHint(int index) => _levelHintGetters[index]?.call(this) ?? '';

  String worldLabel(int index) =>
      _worldLabelGetters[index]?.call(this) ?? 'World $index';

  String chapterTitle(int chapterIndex0) {
    switch (chapterIndex0) {
      case 0:
        return chapter1;
      case 1:
        return chapter2;
      case 2:
        return chapter3;
      case 3:
        return chapter4;
      case 4:
        return chapter5;
      case 5:
        return chapter6;
      case 6:
        return chapter7;
      case 7:
        return chapter8;
      default:
        return 'Chapter ${chapterIndex0 + 1}';
    }
  }

  String supplyTitle(SupplyKind k) => switch (k) {
        SupplyKind.extraTime => supplyExtraTimeTitle,
        SupplyKind.extraChance => supplyExtraChanceTitle,
        SupplyKind.steadyHand => supplySteadyAimTitle,
        SupplyKind.reserveTank => supplyReserveTankTitle,
      };

  String supplyShort(SupplyKind k) => switch (k) {
        SupplyKind.extraTime => supplyExtraTimeShort,
        SupplyKind.extraChance => supplyExtraChanceShort,
        SupplyKind.steadyHand => supplySteadyAimShort,
        SupplyKind.reserveTank => supplyReserveTankShort,
      };

  String gadgetTipTitle(String tipId) => switch (tipId) {
        'portal' => gadgetTipPortalTitle,
        'mirror' => gadgetTipMirrorTitle,
        'ice' => gadgetTipIceTitle,
        'vent' => gadgetTipVentTitle,
        'gravity_orb' => gadgetTipGravityOrbTitle,
        'wind_vane' => gadgetTipWindVaneTitle,
        'sponge' => gadgetTipSpongeTitle,
        'bumper' => gadgetTipBumperTitle,
        'blocker' => gadgetTipBlockerTitle,
        'waterwheel' => gadgetTipWaterwheelTitle,
        'boss' => gadgetTipBossTitle,
        _ => tipId,
      };

  String gadgetTipBody(String tipId) => switch (tipId) {
        'portal' => gadgetTipPortalBody,
        'mirror' => gadgetTipMirrorBody,
        'ice' => gadgetTipIceBody,
        'vent' => gadgetTipVentBody,
        'gravity_orb' => gadgetTipGravityOrbBody,
        'wind_vane' => gadgetTipWindVaneBody,
        'sponge' => gadgetTipSpongeBody,
        'bumper' => gadgetTipBumperBody,
        'blocker' => gadgetTipBlockerBody,
        'waterwheel' => gadgetTipWaterwheelBody,
        'boss' => gadgetTipBossBody,
        _ => tipId,
      };

  String supplyDesc(SupplyKind k) => switch (k) {
        SupplyKind.extraTime => supplyExtraTimeDesc,
        SupplyKind.extraChance => supplyExtraChanceDesc,
        SupplyKind.steadyHand => supplySteadyAimDesc,
        SupplyKind.reserveTank => supplyReserveTankDesc,
      };

  String achievementTitle(AchievementId a) => switch (a) {
        AchievementId.sniper => achSniperTitle,
        AchievementId.billiardPro => achBilliardTitle,
        AchievementId.gentleman => achGentlemanTitle,
        AchievementId.comboMaster => achComboTitle,
        AchievementId.stealthGhost => achStealthTitle,
        AchievementId.blitzRunner => achBlitzTitle,
        AchievementId.dailyVictor => achDailyTitle,
        AchievementId.campaignChampion => achChampionTitle,
      };

  String achievementDesc(AchievementId a) => switch (a) {
        AchievementId.sniper => achSniperDesc,
        AchievementId.billiardPro => achBilliardDesc,
        AchievementId.gentleman => achGentlemanDesc,
        AchievementId.comboMaster => achComboDesc,
        AchievementId.stealthGhost => achStealthDesc,
        AchievementId.blitzRunner => achBlitzDesc,
        AchievementId.dailyVictor => achDailyDesc,
        AchievementId.campaignChampion => achChampionDesc,
      };

  String hatTitle(CharacterHat h) => switch (h) {
        CharacterHat.stageDefault => hatDefaultTitle,
        CharacterHat.propellerCap => hatPropellerTitle,
        CharacterHat.duckFloat => hatDuckTitle,
        CharacterHat.wizardHat => hatWizardTitle,
        CharacterHat.diverHelmet => hatDiverTitle,
        CharacterHat.crown => hatCrownTitle,
        CharacterHat.cowboyHat => hatCowboyTitle,
        CharacterHat.partyCone => hatPartyTitle,
        CharacterHat.snorkelMask => hatSnorkelTitle,
        CharacterHat.flowerCrown => hatFlowerTitle,
      };

  String hatDesc(CharacterHat h) => switch (h) {
        CharacterHat.stageDefault => hatDefaultDesc,
        CharacterHat.propellerCap => hatPropellerDesc,
        CharacterHat.duckFloat => hatDuckDesc,
        CharacterHat.wizardHat => hatWizardDesc,
        CharacterHat.diverHelmet => hatDiverDesc,
        CharacterHat.crown => hatCrownDesc,
        CharacterHat.cowboyHat => hatCowboyDesc,
        CharacterHat.partyCone => hatPartyDesc,
        CharacterHat.snorkelMask => hatSnorkelDesc,
        CharacterHat.flowerCrown => hatFlowerDesc,
      };

  String streamTitle(StreamStyle s) => switch (s) {
        StreamStyle.classic => streamClassicTitle,
        StreamStyle.sparklingSoda => streamSodaTitle,
        StreamStyle.frostSlush => streamFrostTitle,
        StreamStyle.stardust => streamStardustTitle,
        StreamStyle.goldenChampagne => streamChampagneTitle,
        StreamStyle.rainbowPrism => streamRainbowTitle,
        StreamStyle.custom => streamCustomTitle,
        StreamStyle.lavaGlow => streamLavaTitle,
        StreamStyle.mintTea => streamMintTitle,
        StreamStyle.neonPulse => streamNeonTitle,
      };

  String streamDesc(StreamStyle s) => switch (s) {
        StreamStyle.classic => streamClassicDesc,
        StreamStyle.sparklingSoda => streamSodaDesc,
        StreamStyle.frostSlush => streamFrostDesc,
        StreamStyle.stardust => streamStardustDesc,
        StreamStyle.goldenChampagne => streamChampagneDesc,
        StreamStyle.rainbowPrism => streamRainbowDesc,
        StreamStyle.custom => streamCustomDesc,
        StreamStyle.lavaGlow => streamLavaDesc,
        StreamStyle.mintTea => streamMintDesc,
        StreamStyle.neonPulse => streamNeonDesc,
      };

  String petTitle(CompanionPet p) => switch (p) {
        CompanionPet.none => petNoneTitle,
        CompanionPet.rubberDuck => petDuckTitle,
        CompanionPet.frog => petFrogTitle,
        CompanionPet.crab => petCrabTitle,
        CompanionPet.sleepyCat => petCatTitle,
        CompanionPet.penguin => petPenguinTitle,
        CompanionPet.otter => petOtterTitle,
        CompanionPet.pigeon => petPigeonTitle,
      };

  String petDesc(CompanionPet p) => switch (p) {
        CompanionPet.none => petNoneDesc,
        CompanionPet.rubberDuck => petDuckDesc,
        CompanionPet.frog => petFrogDesc,
        CompanionPet.crab => petCrabDesc,
        CompanionPet.sleepyCat => petCatDesc,
        CompanionPet.penguin => petPenguinDesc,
        CompanionPet.otter => petOtterDesc,
        CompanionPet.pigeon => petPigeonDesc,
      };

  String themeLabel(BathroomTheme t) => switch (t) {
        BathroomTheme.autoChapter => roomThemeAutoTitle,
        BathroomTheme.sunnyLoft => roomThemeSunnyTitle,
        BathroomTheme.zenSpa => roomThemeZenTitle,
        BathroomTheme.retroDiner => roomThemePastelTitle,
        BathroomTheme.midnightGlow => roomThemeMoonTitle,
        BathroomTheme.nordicWood => roomThemeNordicTitle,
        BathroomTheme.matchaGarden => roomThemeMatchaTitle,
        BathroomTheme.citrusSorbet => roomThemeCitrusTitle,
        BathroomTheme.blueprintPaper => roomThemeBlueprintTitle,
        BathroomTheme.coralReef => roomThemeCoralTitle,
        BathroomTheme.inkNoir => roomThemeNoirTitle,
      };

  String modifierTitle(ChallengeModifier m) => switch (m) {
        ChallengeModifier.foggyMirror => heatFogTitle,
        ChallengeModifier.microTarget => heatMicroTitle,
        ChallengeModifier.monsoon => heatMonsoonTitle,
        ChallengeModifier.heavyGravity => heatHeavyTitle,
      };

  String modifierDesc(ChallengeModifier m) => switch (m) {
        ChallengeModifier.foggyMirror => heatFogDesc,
        ChallengeModifier.microTarget => heatMicroDesc,
        ChallengeModifier.monsoon => heatMonsoonDesc,
        ChallengeModifier.heavyGravity => heatHeavyDesc,
      };

  String gaugeLabel(TargetKind k) => switch (k) {
        TargetKind.toilet => gaugeBowl,
        TargetKind.bush => gaugeBush,
        TargetKind.pond => gaugePond,
        TargetKind.campfire => gaugeFire,
        TargetKind.bottle => gaugeBottle,
        TargetKind.rowboat => gaugeBoat,
        TargetKind.bucket => gaugeBucket,
        TargetKind.urinal => gaugeUrinal,
        TargetKind.oasis => gaugeOasis,
        TargetKind.fountain => gaugeBasin,
        TargetKind.snowPile => gaugeSnow,
        TargetKind.sink => gaugeSink,
        TargetKind.trough => gaugeTrough,
        TargetKind.crater => gaugeCrater,
        TargetKind.drain => gaugeDrain,
        TargetKind.goldenThrone => gaugeThrone,
        TargetKind.hotSpring => gaugeSpring,
        TargetKind.golfCup => gaugeCup,
        TargetKind.poolFloat => gaugeFloat,
        TargetKind.basketballHoop => gaugeHoop,
        TargetKind.fishbowl => gaugeTank,
        TargetKind.porthole => gaugeHatch,
        TargetKind.birdbath => gaugeBath,
        TargetKind.trophyCup => gaugeTrophy,
        TargetKind.jerrycan => gaugeJerrycan,
        TargetKind.maizeRow => gaugeMaize,
        TargetKind.waterTank => gaugeWaterTank,
        TargetKind.acacia => gaugeAcacia,
        TargetKind.jiko => gaugeJiko,
        TargetKind.dhow => gaugeDhow,
      };

  String graphicsLabel(GraphicsQuality q) => switch (q) {
        GraphicsQuality.auto => gfxAuto,
        GraphicsQuality.low => gfxLow,
        GraphicsQuality.medium => gfxMedium,
        GraphicsQuality.high => gfxHigh,
      };

  String uiThemeLabel(AppUiThemeMode m) => switch (m) {
        AppUiThemeMode.system => themeSystem,
        AppUiThemeMode.light => themeLight,
        AppUiThemeMode.dark => themeDark,
      };

  String masteryRank(String englishRank) => switch (englishRank) {
        'Bronze' => masteryBronze,
        'Silver' => masterySilver,
        'Gold' => masteryGold,
        _ => masteryRookie,
      };

  String metaMissionDesc(String kind, int count) => switch (kind) {
        'bullseyes' => metaMissionBullseyes(count),
        'clearLowMess' => metaMissionClearLowMess(count),
        'playBlitz' => metaMissionPlayBlitz(count),
        'reachCombo' => metaMissionReachCombo(count),
        'collectRings' => metaMissionCollectRings(count),
        'winNoSupplies' => metaMissionWinNoSupplies(count),
        'clearStages' => metaMissionClearStages(count),
        'earnStars' => metaMissionEarnStars(count),
        _ => kind,
      };

  String metaSideQuestLabel(String kind) => switch (kind) {
        'bankShot' => metaSideQuestBank,
        'underParTime' => metaSideQuestPar,
        'combo12' => metaSideQuestCombo,
        'noLidHits' => metaSideQuestLid,
        'collectAllRings' => metaSideQuestRings,
        'messUnder10' => metaSideQuestMess,
        _ => kind,
      };

  String perkRarityLabel(PerkRarity r) => switch (r) {
        PerkRarity.common => perkRarityCommon,
        PerkRarity.rare => perkRarityRare,
        PerkRarity.legendary => perkRarityLegendary,
      };

  String perkTitle(PerkKind p) => switch (p) {
        PerkKind.wideBowl => perk_wide_bowl_title,
        PerkKind.steadyHands => perk_steady_hands_title,
        PerkKind.deepTank => perk_deep_tank_title,
        PerkKind.bankBonus => perk_bank_bonus_title,
        PerkKind.secondWind => perk_second_wind_title,
        PerkKind.luckyRings => perk_lucky_rings_title,
        PerkKind.slowDrain => perk_slow_drain_title,
        PerkKind.magnetMouth => perk_magnet_mouth_title,
        PerkKind.comboKeeper => perk_combo_keeper_title,
        PerkKind.bigSpender => perk_big_spender_title,
        PerkKind.iceBreaker => perk_ice_breaker_title,
        PerkKind.windWhisperer => perk_wind_whisper_title,
        PerkKind.bullseyeBoost => perk_bullseye_boost_title,
        PerkKind.lastDrop => perk_last_drop_title,
        PerkKind.fastFingers => perk_fast_fingers_title,
        PerkKind.luckySeven => perk_lucky_seven_title,
      };

  String perkDesc(PerkKind p) => switch (p) {
        PerkKind.wideBowl => perk_wide_bowl_desc,
        PerkKind.steadyHands => perk_steady_hands_desc,
        PerkKind.deepTank => perk_deep_tank_desc,
        PerkKind.bankBonus => perk_bank_bonus_desc,
        PerkKind.secondWind => perk_second_wind_desc,
        PerkKind.luckyRings => perk_lucky_rings_desc,
        PerkKind.slowDrain => perk_slow_drain_desc,
        PerkKind.magnetMouth => perk_magnet_mouth_desc,
        PerkKind.comboKeeper => perk_combo_keeper_desc,
        PerkKind.bigSpender => perk_big_spender_desc,
        PerkKind.iceBreaker => perk_ice_breaker_desc,
        PerkKind.windWhisperer => perk_wind_whisper_desc,
        PerkKind.bullseyeBoost => perk_bullseye_boost_desc,
        PerkKind.lastDrop => perk_last_drop_desc,
        PerkKind.fastFingers => perk_fast_fingers_desc,
        PerkKind.luckySeven => perk_lucky_seven_desc,
      };

  IconData perkIcon(PerkKind p) => switch (p) {
        PerkKind.wideBowl => Icons.expand_rounded,
        PerkKind.steadyHands => Icons.pan_tool_alt_rounded,
        PerkKind.deepTank => Icons.water_drop_rounded,
        PerkKind.bankBonus => Icons.sports_tennis_rounded,
        PerkKind.secondWind => Icons.favorite_rounded,
        PerkKind.luckyRings => Icons.donut_large_rounded,
        PerkKind.slowDrain => Icons.hourglass_bottom_rounded,
        PerkKind.magnetMouth => Icons.attractions_rounded,
        PerkKind.comboKeeper => Icons.link_rounded,
        PerkKind.bigSpender => Icons.savings_rounded,
        PerkKind.iceBreaker => Icons.ac_unit_rounded,
        PerkKind.windWhisperer => Icons.air_rounded,
        PerkKind.bullseyeBoost => Icons.my_location_rounded,
        PerkKind.lastDrop => Icons.replay_rounded,
        PerkKind.fastFingers => Icons.speed_rounded,
        PerkKind.luckySeven => Icons.filter_7_rounded,
      };

  String curseTitle(CurseKind c) => switch (c) {
        CurseKind.gusty => curse_gusty_title,
        CurseKind.leakyTank => curse_leaky_title,
        CurseKind.skinnyRim => curse_skinny_title,
      };
}
