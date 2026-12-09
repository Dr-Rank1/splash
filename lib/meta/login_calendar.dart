import '../data/economy_config.dart';
import 'day_clock.dart';

/// Result of attempting today's login claim.
class LoginClaimResult {
  const LoginClaimResult({
    required this.dayIndex,
    required this.coins,
    required this.grantFreeze,
    required this.grantSupply,
    required this.alreadyClaimed,
    required this.newStreak,
    required this.freezeRemaining,
  });

  final int dayIndex; // 0..6 within cycle
  final int coins;
  final bool grantFreeze;
  final bool grantSupply;
  final bool alreadyClaimed;
  final int newStreak;
  final int freezeRemaining;
}

/// 7-day escalating login calendar with streak freeze.
class LoginCalendar {
  LoginCalendar._();

  static LoginClaimResult preview({
    required String? lastClaimDayKey,
    required String todayKey,
    required int cycleIndex,
    required int streak,
    required int freezeCharges,
  }) {
    if (lastClaimDayKey != null) {
      final gap = DayClock.daysBetween(lastClaimDayKey, todayKey);
      // Same day, or clock jitter / future stamp: never double-claim / break.
      if (gap <= 0) {
        return LoginClaimResult(
          dayIndex: cycleIndex.clamp(0, EconomyConfig.loginCycleDays - 1),
          coins: 0,
          grantFreeze: false,
          grantSupply: false,
          alreadyClaimed: true,
          newStreak: streak <= 0 ? 1 : streak,
          freezeRemaining: freezeCharges,
        );
      }
    }

    final cont = DayClock.continueStreak(
      lastActiveDayKey: lastClaimDayKey,
      todayKey: todayKey,
      currentStreak: streak,
      freezeCharges: freezeCharges,
    );
    var nextIndex = 0;
    if (lastClaimDayKey != null) {
      final gap = DayClock.daysBetween(lastClaimDayKey, todayKey);
      if (gap == 1 || (gap == 2 && cont.consumedFreeze)) {
        nextIndex = (cycleIndex + 1) % EconomyConfig.loginCycleDays;
      } else {
        nextIndex = 0;
      }
    }
    final coins = EconomyConfig.loginDayCoins[
        nextIndex.clamp(0, EconomyConfig.loginDayCoins.length - 1)];
    final isDay7 = nextIndex == EconomyConfig.loginCycleDays - 1;
    return LoginClaimResult(
      dayIndex: nextIndex,
      coins: coins,
      grantFreeze: isDay7,
      grantSupply: isDay7,
      alreadyClaimed: false,
      newStreak: cont.streak,
      freezeRemaining:
          freezeCharges - (cont.consumedFreeze ? 1 : 0) + (isDay7 ? 1 : 0),
    );
  }
}
