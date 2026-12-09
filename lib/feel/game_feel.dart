import 'dart:math' as math;

import '../hud/hud_logic.dart';

/// Cheap juice controller owned by GameScreen (time-scale, punch, shake).
///
/// Does **not** mutate engine constants — only scales the dt GameScreen feeds
/// into [PhysicsEngine.step] and visual transforms.
class GameFeelController {
  /// Hit-stop window remaining (seconds of wall-clock time).
  double hitStopRemaining = 0;

  /// Camera scale spring (1.0 rest, impulse toward 1.02).
  double cameraPunch = 1.0;
  double _punchVel = 0;

  /// Shake amplitude with exponential falloff (painter reads this).
  double shake = 0;

  /// Win push-in toward target (0–1), visual only.
  double winPushIn = 0;

  /// Win screen flash (0–1).
  double winFlash = 0;

  /// Fail desaturate (0–1).
  double failDesaturate = 0;

  /// Combo edge glow intensity 0–1.
  double comboGlow = 0;

  /// Stream color boost 0–1 while combo is hot.
  double streamBoost = 0;

  /// Localized announcer copy key while active (null when idle).
  String? announcerKey;
  double announcerSec = 0;

  ComboTier _lastTier = ComboTier.none;
  int _lastCombo = 0;

  /// Soft "tsk" requested once when combo breaks.
  bool consumeComboBreakTsk = false;

  static const double hitStopBullseyeSec = 0.055;
  static const double hitStopLidSec = 0.045;
  static const double hitStopTimeScale = 0.18;
  static const double punchImpulse = 0.028;
  static const double punchSpring = 90.0;
  static const double punchDamp = 14.0;

  /// Wall-clock dt → simulation dt (hit-stop dips time scale).
  double scaleDt(double dt, {required bool reducedMotion}) {
    if (reducedMotion || hitStopRemaining <= 0) return dt;
    return dt * hitStopTimeScale;
  }

  void triggerHitStop({
    required bool bullseye,
    required bool reducedMotion,
    required bool qualityAllows,
  }) {
    if (reducedMotion || !qualityAllows) return;
    hitStopRemaining = bullseye ? hitStopBullseyeSec : hitStopLidSec;
  }

  void triggerPunch({
    required bool reducedMotion,
    required bool qualityAllows,
  }) {
    if (reducedMotion || !qualityAllows) return;
    _punchVel += punchImpulse * 60;
    cameraPunch = math.max(cameraPunch, 1.02);
  }

  void triggerShake(
    double amount, {
    required bool reducedMotion,
  }) {
    if (reducedMotion) {
      shake = 0;
      return;
    }
    shake = math.max(shake, amount);
  }

  void triggerWinJuice({required bool reducedMotion}) {
    winFlash = reducedMotion ? 0.25 : 0.7;
    if (!reducedMotion) {
      winPushIn = 1.0;
      triggerPunch(reducedMotion: false, qualityAllows: true);
      triggerShake(3.2, reducedMotion: false);
    }
  }

  void triggerFailJuice({required bool reducedMotion}) {
    failDesaturate = 1.0;
    triggerShake(5.0, reducedMotion: reducedMotion);
  }

  /// Updates combo-driven glow / announcer; sets [consumeComboBreakTsk] on break.
  void observeCombo(int combo, {required bool reducedMotion}) {
    if (combo < _lastCombo && _lastCombo >= 3) {
      consumeComboBreakTsk = true;
      comboGlow *= 0.35;
      streamBoost *= 0.4;
    }
    _lastCombo = combo;
    final tier = comboTierFor(combo);
    if (tier.index > _lastTier.index && tier != ComboTier.none) {
      _lastTier = tier;
      announcerKey = switch (tier) {
        ComboTier.x5 => 'comboOnFire',
        ComboTier.x10 => 'comboHeatingUp',
        ComboTier.x15 => 'comboBlazing',
        ComboTier.x25 => 'comboLegendary',
        ComboTier.none => null,
      };
      announcerSec = reducedMotion ? 0.6 : 1.35;
      comboGlow = 1.0;
      streamBoost = switch (tier) {
        ComboTier.x5 => 0.35,
        ComboTier.x10 => 0.55,
        ComboTier.x15 => 0.75,
        ComboTier.x25 => 1.0,
        ComboTier.none => 0.0,
      };
    } else if (tier == ComboTier.none) {
      _lastTier = ComboTier.none;
    } else {
      _lastTier = tier;
    }
  }

  bool takeComboBreakTsk() {
    if (!consumeComboBreakTsk) return false;
    consumeComboBreakTsk = false;
    return true;
  }

  void tick(double dt, {required bool reducedMotion}) {
    if (hitStopRemaining > 0) {
      hitStopRemaining = math.max(0.0, hitStopRemaining - dt);
    }

    // Critically damped-ish spring back to 1.0.
    final x = cameraPunch - 1.0;
    _punchVel += (-punchSpring * x - punchDamp * _punchVel) * dt;
    cameraPunch = (cameraPunch + _punchVel * dt).clamp(0.96, 1.06);
    if (x.abs() < 0.0008 && _punchVel.abs() < 0.01) {
      cameraPunch = 1.0;
      _punchVel = 0;
    }
    if (reducedMotion) {
      cameraPunch = 1.0;
      _punchVel = 0;
      shake = 0;
      winPushIn = 0;
    } else {
      // Shake falloff ~e^(-12t) feel.
      if (shake > 0.02) {
        shake *= math.exp(-dt * 12.0);
      } else {
        shake = 0;
      }
      if (winPushIn > 0.01) {
        winPushIn = math.max(0.0, winPushIn - dt * 0.85);
      } else {
        winPushIn = 0;
      }
    }
    if (winFlash > 0.01) {
      winFlash = math.max(0.0, winFlash - dt * 2.4);
    } else {
      winFlash = 0;
    }

    if (announcerSec > 0) {
      announcerSec = math.max(0.0, announcerSec - dt);
      if (announcerSec <= 0) announcerKey = null;
    }
    if (comboGlow > 0.01) {
      comboGlow = math.max(0.0, comboGlow - dt * 0.35);
    } else {
      comboGlow = 0;
    }
    if (streamBoost > 0.01 && comboTierFor(_lastCombo) == ComboTier.none) {
      streamBoost = math.max(0.0, streamBoost - dt * 0.5);
    }
    if (failDesaturate > 0.01) {
      failDesaturate = math.max(0.0, failDesaturate - dt * 1.6);
    } else {
      failDesaturate = 0;
    }
  }
}
