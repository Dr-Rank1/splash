import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/onboarding/coach_mark_controller.dart';
import 'package:splash_arcade/onboarding/onboarding_config.dart';
import 'package:splash_arcade/services/progress_codec.dart';

void main() {
  group('CoachMarkController', () {
    test('advances on matching events and completes', () {
      final coach = CoachMarkController();
      coach.start(const [
        CoachMarkStep(
          id: 'aim',
          title: 'Aim',
          body: 'Move',
          advanceOn: CoachMarkEvent.aimChanged,
        ),
        CoachMarkStep(
          id: 'flow',
          title: 'Flow',
          body: 'Pour',
          advanceOn: CoachMarkEvent.flowStarted,
        ),
        CoachMarkStep(
          id: 'win',
          title: 'Win',
          body: 'Clear',
          advanceOn: CoachMarkEvent.levelWon,
        ),
      ]);

      expect(coach.isActive, isTrue);
      expect(coach.current?.id, 'aim');

      coach.onEvent(CoachMarkEvent.flowStarted); // ignored
      expect(coach.current?.id, 'aim');

      coach.onEvent(CoachMarkEvent.aimChanged);
      expect(coach.current?.id, 'flow');

      coach.onEvent(CoachMarkEvent.flowStarted);
      expect(coach.current?.id, 'win');

      coach.onEvent(CoachMarkEvent.levelWon);
      expect(coach.isActive, isFalse);
      expect(coach.current, isNull);
    });

    test('skip and resume via restart index', () {
      final coach = CoachMarkController();
      final steps = List.generate(
        4,
        (i) => CoachMarkStep(
          id: 's$i',
          title: 'T$i',
          body: 'B$i',
          advanceOn: CoachMarkEvent.dismissed,
        ),
      );
      coach.start(steps);
      coach.skip();
      expect(coach.index, 1);

      coach.skipAll();
      expect(coach.isActive, isFalse);

      coach.start(steps, at: 2);
      expect(coach.isActive, isTrue);
      expect(coach.current?.id, 's2');
    });
  });

  group('onboarding versioning', () {
    test('fresh progress needs onboarding', () {
      final fresh = PlayerProgress.initial();
      expect(fresh.onboardingVersion, 0);
      expect(
        fresh.onboardingVersion < OnboardingConfig.currentVersion,
        isTrue,
      );
    });

    test('legacy saves without onboardingVersion key are treated as done', () {
      final map = ProgressCodec.toMap(
        PlayerProgress.initial().copyWith(coins: 50),
      )..remove('onboardingVersion');
      map.remove('onboardingStep');
      final migrated = ProgressCodec.fromMap(map);
      expect(migrated.onboardingVersion, OnboardingConfig.currentVersion);
      expect(
        migrated.onboardingVersion < OnboardingConfig.currentVersion,
        isFalse,
      );
    });

    test('onboarding step persists for resume', () {
      final mid = PlayerProgress.initial().copyWith(
        onboardingStep: OnboardingConfig.phaseControls,
      );
      final roundTrip = ProgressCodec.tryDecode(ProgressCodec.encode(mid))!;
      expect(roundTrip.onboardingStep, OnboardingConfig.phaseControls);
      expect(roundTrip.onboardingVersion, 0);
    });
  });
}
