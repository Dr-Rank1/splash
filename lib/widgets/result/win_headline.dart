import 'package:splash_arcade/l10n/app_localizations.dart';

import '../../data/levels.dart';
import '../../models/game_models.dart';

/// Mode-aware victory headline for the reward ceremony.
String winCeremonyHeadline({
  required AppLocalizations l10n,
  required GameMode mode,
  required LevelResult result,
}) {
  final isFinale = mode == GameMode.campaignSingle &&
      result.levelIndex >= LevelCatalog.allCampaignAndPuzzles.length;
  return switch (mode) {
    GameMode.partyPass || GameMode.splitDuel =>
      result.partySummary ?? l10n.win2pMatchComplete,
    GameMode.blitz => l10n.winBlitzComplete(result.blitzCleared),
    GameMode.daily => l10n.winDailyCleared,
    GameMode.stealth => l10n.winStealthClear,
    GameMode.burstPuzzle => l10n.winBurstComplete,
    GameMode.bossRush => l10n.winBossDefeated,
    GameMode.endless => l10n.winCleanSplash,
    _ => isFinale
        ? l10n.winAllStagesMastered
        : l10n.winStageClear(result.levelIndex),
  };
}
