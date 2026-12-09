import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/feel/character_mood.dart';
import 'package:splash_arcade/feel/game_feel.dart';
import 'package:splash_arcade/hud/hud_logic.dart';

void main() {
  group('deriveCharacterMood', () {
    test('relief wins over everything', () {
      expect(
        deriveCharacterMood(
          isWon: true,
          isFlowing: true,
          tankRatio: 0.05,
          patienceRatio: 0.05,
          recentSpill: true,
          recentBullseye: true,
        ),
        CharacterMood.relief,
      );
    });

    test('oops before joy before panic', () {
      expect(
        deriveCharacterMood(
          isWon: false,
          isFlowing: false,
          tankRatio: 0.1,
          patienceRatio: 0.1,
          recentSpill: true,
          recentBullseye: true,
        ),
        CharacterMood.oops,
      );
      expect(
        deriveCharacterMood(
          isWon: false,
          isFlowing: false,
          tankRatio: 0.1,
          patienceRatio: 0.1,
          recentSpill: false,
          recentBullseye: true,
        ),
        CharacterMood.joy,
      );
      expect(
        deriveCharacterMood(
          isWon: false,
          isFlowing: false,
          tankRatio: 0.19,
          patienceRatio: 1.0,
          recentSpill: false,
          recentBullseye: false,
        ),
        CharacterMood.panic,
      );
      expect(
        deriveCharacterMood(
          isWon: false,
          isFlowing: false,
          tankRatio: 1.0,
          patienceRatio: 0.19,
          recentSpill: false,
          recentBullseye: false,
        ),
        CharacterMood.panic,
      );
    });

    test('focused while flowing else calm', () {
      expect(
        deriveCharacterMood(
          isWon: false,
          isFlowing: true,
          tankRatio: 0.5,
          patienceRatio: 0.5,
          recentSpill: false,
          recentBullseye: false,
        ),
        CharacterMood.focused,
      );
      expect(
        deriveCharacterMood(
          isWon: false,
          isFlowing: false,
          tankRatio: 0.5,
          patienceRatio: 0.5,
          recentSpill: false,
          recentBullseye: false,
        ),
        CharacterMood.calm,
      );
    });
  });

  group('GameFeelController combo tiers', () {
    test('escalates announcer at 5/10/15/25', () {
      final feel = GameFeelController();
      feel.observeCombo(5, reducedMotion: false);
      expect(feel.announcerKey, 'comboOnFire');
      expect(comboTierFor(5), ComboTier.x5);

      feel.observeCombo(10, reducedMotion: false);
      expect(feel.announcerKey, 'comboHeatingUp');

      feel.observeCombo(15, reducedMotion: false);
      expect(feel.announcerKey, 'comboBlazing');

      feel.observeCombo(25, reducedMotion: false);
      expect(feel.announcerKey, 'comboLegendary');
      expect(feel.streamBoost, greaterThan(0.9));
    });

    test('combo break requests soft tsk', () {
      final feel = GameFeelController();
      feel.observeCombo(6, reducedMotion: false);
      feel.observeCombo(0, reducedMotion: false);
      expect(feel.takeComboBreakTsk(), isTrue);
      expect(feel.takeComboBreakTsk(), isFalse);
    });

    test('reducedMotion skips hit-stop and punch', () {
      final feel = GameFeelController();
      feel.triggerHitStop(
        bullseye: true,
        reducedMotion: true,
        qualityAllows: true,
      );
      expect(feel.hitStopRemaining, 0);
      expect(feel.scaleDt(0.016, reducedMotion: true), 0.016);

      feel.triggerPunch(reducedMotion: true, qualityAllows: true);
      expect(feel.cameraPunch, 1.0);

      feel.triggerShake(4, reducedMotion: true);
      expect(feel.shake, 0);
    });

    test('hit-stop scales dt when active', () {
      final feel = GameFeelController();
      feel.triggerHitStop(
        bullseye: true,
        reducedMotion: false,
        qualityAllows: true,
      );
      expect(feel.hitStopRemaining, greaterThan(0));
      expect(
        feel.scaleDt(0.016, reducedMotion: false),
        closeTo(0.016 * GameFeelController.hitStopTimeScale, 1e-9),
      );
    });
  });
}
