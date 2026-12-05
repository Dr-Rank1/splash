import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_splash/services/progress_repository.dart';
import 'package:midnight_splash/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ProgressRepository persists progress, theme, and autoFlowOnAim',
      () async {
    SharedPreferences.setMockInitialValues({});
    final repo = ProgressRepository();

    final initial = await repo.load();
    expect(initial.highestUnlockedLevel, 1);
    expect(initial.selectedTheme, BathroomTheme.autoChapter);
    expect(initial.autoFlowOnAim, isFalse);

    final updated = initial.copyWith(
      highestUnlockedLevel: 14,
      starsByLevel: {1: 3, 2: 2, 14: 3},
      bestAccuracyByLevel: {1: 0.94, 2: 0.78},
      endlessBestScore: 4200,
      endlessBestStreak: 5,
      totalFlushes: 14,
      sfxEnabled: false,
      autoFlowOnAim: true,
      selectedTheme: BathroomTheme.zenSpa,
    );
    await repo.save(updated);

    final loaded = await repo.load();
    expect(loaded.highestUnlockedLevel, 14);
    expect(loaded.totalStars, 8);
    expect(loaded.endlessBestScore, 4200);
    expect(loaded.sfxEnabled, isFalse);
    expect(loaded.autoFlowOnAim, isTrue);
    expect(loaded.selectedTheme, BathroomTheme.zenSpa);

    final afterReset = await repo.resetStatsKeepSettings(loaded);
    expect(afterReset.highestUnlockedLevel, 1);
    expect(afterReset.totalStars, 0);
    expect(afterReset.autoFlowOnAim, isTrue);
    expect(afterReset.selectedTheme, BathroomTheme.zenSpa);
  });
}
