import 'package:splash_arcade/l10n/app_localizations.dart';

import '../../models/game_models.dart';

/// Fortune-wheel prize ids claimed after a win.
enum BonusWheelPrize {
  coins15('coins_15', coins: 15),
  coins30('coins_30', coins: 30),
  coins50('coins_50', coins: 50),
  extraTime('extra_time', coins: 5, supply: SupplyKind.extraTime),
  steadyHand('steady_hand', coins: 5, supply: SupplyKind.steadyHand),
  reserveTank('reserve_tank', coins: 5, supply: SupplyKind.reserveTank);

  const BonusWheelPrize(this.id, {required this.coins, this.supply});

  final String id;
  final int coins;
  final SupplyKind? supply;
}

/// Localized label for a [BonusWheelPrize].
String localizedBonusWheelPrize(BonusWheelPrize prize, AppLocalizations l10n) =>
    switch (prize) {
      BonusWheelPrize.coins15 => l10n.wheelPrizeCoins15,
      BonusWheelPrize.coins30 => l10n.wheelPrizeCoins30,
      BonusWheelPrize.coins50 => l10n.wheelPrizeCoins50Jackpot,
      BonusWheelPrize.extraTime => l10n.wheelPrizeExtraTime,
      BonusWheelPrize.steadyHand => l10n.wheelPrizeSteadyHand,
      BonusWheelPrize.reserveTank => l10n.wheelPrizeReserveTank,
    };
