import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/services/progress_codec.dart';

void main() {
  test('progress export/import round-trip preserves fields', () {
    final original = PlayerProgress.initial().copyWith(
      highestUnlockedLevel: 12,
      coins: 240,
      starsByLevel: {1: 3, 2: 2, 5: 1},
      bestAccuracyByLevel: {1: 0.92, 2: 0.55},
      endlessBestScore: 880,
      endlessBestStreak: 7,
      totalFlushes: 44,
      blitzBestCount: 5,
      bossRushBest: 2,
      dailyStreakCount: 3,
      aimScheme: AimScheme.joystick,
      leftHanded: true,
      hudScale: 1.15,
      displayName: 'Rank',
      totalPlaySeconds: 3725,
      joinedAtMs: 1700000000000,
      dailyHistory: const ['2026-3-1', '2026-3-2', '2026-3-8'],
      analyticsConsent: true,
      masterVolume: 0.8,
      musicVolume: 0.5,
      sfxVolume: 0.9,
      ambienceVolume: 0.4,
      hitsByTarget: {'toilet': 120, 'urinal': 40},
      earnedAchievements: {AchievementId.sniper, AchievementId.dailyVictor},
    );

    final encoded = ProgressCodec.encode(original);
    final decoded = ProgressCodec.tryDecode(encoded);

    expect(decoded, isNotNull);
    expect(decoded!.highestUnlockedLevel, 12);
    expect(decoded.coins, 240);
    expect(decoded.starsByLevel[1], 3);
    expect(decoded.bestAccuracyByLevel[1], closeTo(0.92, 1e-9));
    expect(decoded.endlessBestScore, 880);
    expect(decoded.displayName, 'Rank');
    expect(decoded.totalPlaySeconds, 3725);
    expect(decoded.joinedAtMs, 1700000000000);
    expect(decoded.dailyHistory, ['2026-3-1', '2026-3-2', '2026-3-8']);
    expect(decoded.analyticsConsent, isTrue);
    expect(decoded.masterVolume, closeTo(0.8, 1e-9));
    expect(decoded.musicVolume, closeTo(0.5, 1e-9));
    expect(decoded.sfxVolume, closeTo(0.9, 1e-9));
    expect(decoded.ambienceVolume, closeTo(0.4, 1e-9));
    expect(decoded.hitsByTarget['toilet'], 120);
    expect(decoded.earnedAchievements, contains(AchievementId.sniper));
    expect(decoded.aimScheme, AimScheme.joystick);
    expect(decoded.leftHanded, isTrue);
    expect(decoded.hudScale, closeTo(1.15, 1e-9));
  });

  test('progress merge keeps max records and unions unlocks', () {
    final a = PlayerProgress.initial().copyWith(
      coins: 10,
      endlessBestScore: 100,
      unlockedHats: {CharacterHat.stageDefault, CharacterHat.wizardHat},
      dailyHistory: const ['2026-3-1'],
      totalPlaySeconds: 50,
    );
    final b = PlayerProgress.initial().copyWith(
      coins: 40,
      endlessBestScore: 80,
      unlockedHats: {CharacterHat.stageDefault, CharacterHat.crown},
      dailyHistory: const ['2026-3-2'],
      totalPlaySeconds: 90,
      displayName: 'Import',
    );

    final merged = ProgressCodec.merge(a, b);
    expect(merged.coins, 40);
    expect(merged.endlessBestScore, 100);
    expect(merged.unlockedHats, contains(CharacterHat.wizardHat));
    expect(merged.unlockedHats, contains(CharacterHat.crown));
    expect(merged.dailyHistory, containsAll(['2026-3-1', '2026-3-2']));
    expect(merged.totalPlaySeconds, 90);
    expect(merged.displayName, 'Import');
  });

  test('display name sanitize clamps length', () {
    expect(PlayerProgress.sanitizeDisplayName('  '), 'Player');
    expect(PlayerProgress.sanitizeDisplayName('abcdefghijklmnop').length, 16);
    expect(
      PlayerProgress.sanitizeDisplayName('abcdefghijklmnopq').length,
      16,
    );
  });

  test('daily history caps at 56 entries', () {
    var p = PlayerProgress.initial();
    for (var i = 0; i < 60; i++) {
      p = p.withDailyHistoryDate('2026-1-$i');
    }
    expect(p.dailyHistory.length, PlayerProgress.dailyHistoryCap);
    expect(p.dailyHistory.first, '2026-1-4');
  });
}
