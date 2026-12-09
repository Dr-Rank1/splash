import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/data/economy_config.dart';
import 'package:splash_arcade/meta/day_clock.dart';
import 'package:splash_arcade/meta/login_calendar.dart';
import 'package:splash_arcade/meta/mission_generator.dart';
import 'package:splash_arcade/meta/xp_curve.dart';

void main() {
  group('XpCurve', () {
    test('level N needs xpBase + xpPerLevel * N', () {
      expect(XpCurve.xpToAdvance(1), EconomyConfig.xpBase + EconomyConfig.xpPerLevel);
      expect(XpCurve.xpToAdvance(5), EconomyConfig.xpBase + EconomyConfig.xpPerLevel * 5);
    });

    test('levelFromXp climbs smoothly', () {
      expect(XpCurve.levelFromXp(0), 1);
      final need1 = XpCurve.xpToAdvance(1);
      expect(XpCurve.levelFromXp(need1 - 1), 1);
      expect(XpCurve.levelFromXp(need1), 2);
      final need2 = need1 + XpCurve.xpToAdvance(2);
      expect(XpCurve.levelFromXp(need2), 3);
    });

    test('levelsGained lists crossed levels', () {
      final a = XpCurve.totalXpForLevel(2);
      final b = XpCurve.totalXpForLevel(4);
      expect(XpCurve.levelsGained(a, b), [3, 4]);
    });

    test('progressInLevel is in 0..1', () {
      final into = XpCurve.totalXpForLevel(3) + 10;
      final p = XpCurve.progressInLevel(into);
      expect(p, greaterThan(0));
      expect(p, lessThan(1));
    });
  });

  group('MissionGenerator', () {
    test('daily pack is deterministic for a day key', () {
      final a = MissionGenerator.dailyFor('2026-05-01');
      final b = MissionGenerator.dailyFor('2026-05-01');
      expect(a.length, EconomyConfig.dailyMissionCount);
      expect(a.map((m) => m.id).toList(), b.map((m) => m.id).toList());
      expect(a.map((m) => m.kind).toSet().length, a.length);
    });

    test('different days differ', () {
      final a = MissionGenerator.dailyFor('2026-05-01');
      final b = MissionGenerator.dailyFor('2026-05-02');
      expect(a.map((m) => m.id).toList(), isNot(b.map((m) => m.id).toList()));
    });

    test('weekly pack is deterministic', () {
      final a = MissionGenerator.weeklyFor('2026-W18');
      final b = MissionGenerator.weeklyFor('2026-W18');
      expect(a.length, EconomyConfig.weeklyMissionCount);
      expect(a.map((m) => '${m.kind}:${m.target}').toList(),
          b.map((m) => '${m.kind}:${m.target}').toList());
    });

    test('reroll is deterministic for salt', () {
      final a = MissionGenerator.rerollDaily(
        dayKey: '2026-05-01',
        slot: 0,
        salt: 3,
        avoid: {},
      );
      final b = MissionGenerator.rerollDaily(
        dayKey: '2026-05-01',
        slot: 0,
        salt: 3,
        avoid: {},
      );
      expect(a.kind, b.kind);
      expect(a.target, b.target);
      expect(a.id, b.id);
    });
  });

  group('DayClock + LoginCalendar', () {
    test('dayKey uses local calendar date', () {
      final d = DateTime(2026, 3, 9, 23, 30);
      expect(DayClock.dayKey(d), '2026-03-09');
    });

    test('future last-claim does not break streak (clock jitter)', () {
      final cont = DayClock.continueStreak(
        lastActiveDayKey: '2026-03-10',
        todayKey: '2026-03-09',
        currentStreak: 5,
        freezeCharges: 0,
      );
      expect(cont.streak, 5);
      expect(cont.consumedFreeze, isFalse);
    });

    test('gap of 1 continues streak', () {
      final cont = DayClock.continueStreak(
        lastActiveDayKey: '2026-03-08',
        todayKey: '2026-03-09',
        currentStreak: 4,
        freezeCharges: 0,
      );
      expect(cont.streak, 5);
    });

    test('gap of 2 consumes freeze when available', () {
      final cont = DayClock.continueStreak(
        lastActiveDayKey: '2026-03-07',
        todayKey: '2026-03-09',
        currentStreak: 4,
        freezeCharges: 1,
      );
      expect(cont.streak, 5);
      expect(cont.consumedFreeze, isTrue);
    });

    test('gap of 2 without freeze resets', () {
      final cont = DayClock.continueStreak(
        lastActiveDayKey: '2026-03-07',
        todayKey: '2026-03-09',
        currentStreak: 4,
        freezeCharges: 0,
      );
      expect(cont.streak, 1);
      expect(cont.consumedFreeze, isFalse);
    });

    test('login preview same day is already claimed', () {
      final preview = LoginCalendar.preview(
        lastClaimDayKey: '2026-03-09',
        todayKey: '2026-03-09',
        cycleIndex: 2,
        streak: 3,
        freezeCharges: 0,
      );
      expect(preview.alreadyClaimed, isTrue);
      expect(preview.coins, 0);
    });

    test('login advances cycle and day 7 grants freeze', () {
      final preview = LoginCalendar.preview(
        lastClaimDayKey: '2026-03-08',
        todayKey: '2026-03-09',
        cycleIndex: 5,
        streak: 6,
        freezeCharges: 0,
      );
      expect(preview.alreadyClaimed, isFalse);
      expect(preview.dayIndex, 6);
      expect(preview.grantFreeze, isTrue);
      expect(preview.grantSupply, isTrue);
      expect(preview.coins, EconomyConfig.loginDayCoins[6]);
    });

    test('clock jitter on login treats as already claimed', () {
      final preview = LoginCalendar.preview(
        lastClaimDayKey: '2026-03-10',
        todayKey: '2026-03-09',
        cycleIndex: 3,
        streak: 4,
        freezeCharges: 0,
      );
      expect(preview.alreadyClaimed, isTrue);
      expect(preview.dayIndex, 3);
      expect(preview.newStreak, 4);
      expect(preview.coins, 0);
    });
  });
}
