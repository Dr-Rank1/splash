import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_splash/models/game_models.dart';
import 'package:midnight_splash/services/progress_repository.dart';
import 'package:midnight_splash/theme/app_theme.dart';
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
      selectedTheme: BathroomTheme.zenSpa,
    );
    await repo.save(updated);

    final loaded = await repo.load();
    expect(loaded.highestUnlockedLevel, 20);
    expect(loaded.coins, 125);
    expect(loaded.stockOf(SupplyKind.extraTime), 3);
    expect(loaded.stockOf(SupplyKind.extraChance), 1);
    expect(loaded.totalStars, 8);
    expect(loaded.autoFlowOnAim, isTrue);
    expect(loaded.tiltToAim, isTrue);

    final afterReset = await repo.resetStatsKeepSettings(loaded);
    expect(afterReset.highestUnlockedLevel, 1);
    expect(afterReset.coins, 30);
    expect(afterReset.autoFlowOnAim, isTrue);
    expect(afterReset.tiltToAim, isTrue);
  });
}
