import 'package:flutter/foundation.dart';

/// Quantized HUD values so meters rebuild far less than 60 Hz.
class GameHudBus {
  final ValueNotifier<double> bowlFill = ValueNotifier(0.0);
  final ValueNotifier<double> secondaryFill = ValueNotifier(1.0);
  final ValueNotifier<double> bladder = ValueNotifier(1.0);
  final ValueNotifier<double> messRatio = ValueNotifier(0.0);
  final ValueNotifier<double> patience = ValueNotifier(1.0);
  final ValueNotifier<double> stealthNoise = ValueNotifier(0.0);
  final ValueNotifier<int> combo = ValueNotifier(0);
  final ValueNotifier<int> lives = ValueNotifier(3);
  final ValueNotifier<double> angleDeg = ValueNotifier(32.0);
  final ValueNotifier<double> force = ValueNotifier(0.56);
  final ValueNotifier<bool> isFlowing = ValueNotifier(false);
  final ValueNotifier<bool> lidOpen = ValueNotifier(true);
  final ValueNotifier<double> surgeFlash = ValueNotifier(0.0);
  final ValueNotifier<double> blitzRemaining = ValueNotifier(60.0);
  final ValueNotifier<int> blitzCleared = ValueNotifier(0);
  final ValueNotifier<double> p1DuelFill = ValueNotifier(0.0);
  final ValueNotifier<double> p2DuelFill = ValueNotifier(0.0);
  final ValueNotifier<int> endlessScore = ValueNotifier(0);

  /// Drives CustomPainter.repaint without rebuilding the widget tree.
  final ValueNotifier<int> frameTick = ValueNotifier(0);

  double ambientTime = 0.0;
  double cameraShake = 0.0;
  bool isDraggingAim = false;

  void dispose() {
    bowlFill.dispose();
    secondaryFill.dispose();
    bladder.dispose();
    messRatio.dispose();
    patience.dispose();
    stealthNoise.dispose();
    combo.dispose();
    lives.dispose();
    angleDeg.dispose();
    force.dispose();
    isFlowing.dispose();
    lidOpen.dispose();
    surgeFlash.dispose();
    blitzRemaining.dispose();
    blitzCleared.dispose();
    p1DuelFill.dispose();
    p2DuelFill.dispose();
    endlessScore.dispose();
    frameTick.dispose();
  }

  static double _q01(double v, [int steps = 40]) =>
      (v.clamp(0.0, 1.0) * steps).round() / steps;

  static double _qAngle(double v) => (v * 2).round() / 2.0;

  static double _qForce(double v) => (v * 50).round() / 50.0;

  void bumpFrame() {
    frameTick.value = frameTick.value + 1;
  }

  void setLives(int value) {
    if (lives.value != value) lives.value = value;
  }

  void setEndlessScore(int value) {
    if (endlessScore.value != value) endlessScore.value = value;
  }

  void setBlitz({required double remaining, required int cleared}) {
    final r = remaining.ceilToDouble();
    if (blitzRemaining.value != r) blitzRemaining.value = r;
    if (blitzCleared.value != cleared) blitzCleared.value = cleared;
  }

  void syncFromEngine({
    required double bowlFillValue,
    required double secondaryFillValue,
    required double bladderValue,
    required double messRatioValue,
    required double patienceValue,
    required double stealthNoiseValue,
    required int comboValue,
    required double angleValue,
    required double forceValue,
    required bool flowing,
    required bool lid,
    required double surgeBannerSec,
    double? p1Fill,
    double? p2Fill,
  }) {
    final bf = _q01(bowlFillValue);
    if (bowlFill.value != bf) bowlFill.value = bf;

    final sf = _q01(secondaryFillValue);
    if (secondaryFill.value != sf) secondaryFill.value = sf;

    final bl = _q01(bladderValue);
    if (bladder.value != bl) bladder.value = bl;

    final mr = _q01(messRatioValue);
    if (messRatio.value != mr) messRatio.value = mr;

    final pt = _q01(patienceValue);
    if (patience.value != pt) patience.value = pt;

    final sn = _q01(stealthNoiseValue, 20);
    if (stealthNoise.value != sn) stealthNoise.value = sn;

    if (combo.value != comboValue) combo.value = comboValue;

    final ang = _qAngle(angleValue);
    if (angleDeg.value != ang) angleDeg.value = ang;

    final fr = _qForce(forceValue);
    if (force.value != fr) force.value = fr;

    if (isFlowing.value != flowing) isFlowing.value = flowing;
    if (lidOpen.value != lid) lidOpen.value = lid;

    final surge = surgeBannerSec > 0 ? 1.0 : 0.0;
    if (surgeFlash.value != surge) surgeFlash.value = surge;

    if (p1Fill != null) {
      final v = _q01(p1Fill);
      if (p1DuelFill.value != v) p1DuelFill.value = v;
    }
    if (p2Fill != null) {
      final v = _q01(p2Fill);
      if (p2DuelFill.value != v) p2DuelFill.value = v;
    }
  }
}
