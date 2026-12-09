import 'package:splash_arcade/l10n/app_localizations.dart';

import '../../data/economy_config.dart';
import '../../models/game_models.dart';

/// Daily scratch ticket prize kinds (unchanged odds/rewards).
enum ScratchPrizeKind {
  coins20,
  coins35,
  jackpotCoins50,
  extraTimePack,
  steadyHandPack,
  reserveTankPack;

  int get bonusCoins => switch (this) {
        ScratchPrizeKind.coins20 => EconomyConfig.scratchCoins20,
        ScratchPrizeKind.coins35 => EconomyConfig.scratchCoins35,
        ScratchPrizeKind.jackpotCoins50 => EconomyConfig.scratchJackpotCoins,
        _ => EconomyConfig.scratchPackBonusCoins,
      };

  SupplyKind? get bonusSupply => switch (this) {
        ScratchPrizeKind.extraTimePack => SupplyKind.extraTime,
        ScratchPrizeKind.steadyHandPack => SupplyKind.steadyHand,
        ScratchPrizeKind.reserveTankPack => SupplyKind.reserveTank,
        _ => null,
      };
}

String scratchPrizeLabel(ScratchPrizeKind kind, AppLocalizations l10n) =>
    switch (kind) {
      ScratchPrizeKind.coins20 => l10n.scratchPrizeCoins20,
      ScratchPrizeKind.coins35 => l10n.scratchPrizeCoins35,
      ScratchPrizeKind.jackpotCoins50 => l10n.scratchPrizeJackpot50,
      ScratchPrizeKind.extraTimePack => l10n.scratchPrizeExtraTime,
      ScratchPrizeKind.steadyHandPack => l10n.scratchPrizeSteadyHand,
      ScratchPrizeKind.reserveTankPack => l10n.scratchPrizeReserveTank,
    };
