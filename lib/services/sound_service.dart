import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import '../models/game_models.dart';

/// Plays synthesized WAV sound effects and Android haptic feedback with throttling
/// so rapid droplet collisions sound smooth and never flood the audio mixer.
class SoundService {
  SoundService({this.testMode = false});

  final bool testMode;
  bool sfxEnabled = true;
  bool hapticsEnabled = true;

  final List<AudioPlayer> _pool = [];
  int _poolIndex = 0;
  final Map<String, DateTime> _lastPlayed = {};
  bool _initialized = false;

  Future<void> init() async {
    if (testMode || _initialized) return;
    _initialized = true;
    try {
      for (var i = 0; i < 8; i++) {
        final player = AudioPlayer();
        await player.setReleaseMode(ReleaseMode.stop);
        _pool.add(player);
      }
    } catch (_) {
      // Safe no-op on unsupported test/headless environments
    }
  }

  void handleEngineEvent(
    EngineEvent event, {
    TargetKind? targetKind,
    int comboStreak = 0,
  }) {
    switch (event) {
      case EngineEvent.splashIn:
        _playTargetHit(targetKind, isBullseye: false);
      case EngineEvent.bullseyeHit:
        if (comboStreak >= 3) {
          final noteIdx = ((comboStreak - 3) ~/ 2).clamp(0, 5);
          _playThrottled('sfx/chime_$noteIdx.wav', minGapMs: 75, volume: 0.45);
        } else {
          _playTargetHit(targetKind, isBullseye: true);
        }
        _hapticLight();
      case EngineEvent.rimClink:
        _playThrottled('sfx/rim_clink.wav', minGapMs: 85, volume: 0.55);
        _hapticLight();
      case EngineEvent.floorSplat:
        _playThrottled('sfx/floor_splat.wav', minGapMs: 110, volume: 0.45);
      case EngineEvent.lidFlipped:
        _playThrottled('sfx/lid_flip.wav', minGapMs: 80, volume: 0.78);
        _hapticDoubleSnap();
      case EngineEvent.physicsShifted:
        _playThrottled('sfx/shift_alert.wav', minGapMs: 400, volume: 0.7);
        _hapticMedium();
      case EngineEvent.levelWon:
        _playThrottled('sfx/flush_win.wav', minGapMs: 300, volume: 0.85);
        _hapticDoubleSnap();
      case EngineEvent.attemptFailed:
        _playThrottled('sfx/fail_buzz.wav', minGapMs: 300, volume: 0.75);
        _hapticHeavy();
      case EngineEvent.bumperHit:
        _playThrottled('sfx/bumper_boing.wav', minGapMs: 85, volume: 0.62);
        _hapticMedium();
      case EngineEvent.coinPickup:
        _playThrottled('sfx/coin_ping.wav', minGapMs: 120, volume: 0.78);
        _hapticDoubleSnap();
      case EngineEvent.wheelSpun:
        _playThrottled('sfx/wheel_tick.wav', minGapMs: 90, volume: 0.5);
        _hapticLight();
      case EngineEvent.stealthQuiet:
        _playThrottled('sfx/quiet_shh.wav', minGapMs: 95, volume: 0.34);
        _hapticLight();
      case EngineEvent.sleeperWoke:
        _playThrottled('sfx/wake_alarm.wav', minGapMs: 400, volume: 0.85);
        _hapticHeavy();
      case EngineEvent.blockerHit:
        _playThrottled('sfx/metal_clang.wav', minGapMs: 110, volume: 0.55);
        _hapticMedium();
      case EngineEvent.portalWarp:
        _playThrottled('sfx/portal_warp.wav', minGapMs: 120, volume: 0.65);
        _hapticLight();
      case EngineEvent.iceCrack:
        _playThrottled('sfx/ice_crack.wav', minGapMs: 85, volume: 0.62);
        _hapticLight();
      case EngineEvent.bubblePop:
        _playThrottled('sfx/bubble_pop.wav', minGapMs: 90, volume: 0.68);
        _hapticLight();
      case EngineEvent.sensorZap:
        _playThrottled('sfx/sensor_zap.wav', minGapMs: 180, volume: 0.72);
        _hapticDoubleSnap();
      case EngineEvent.spongeSquish:
        _playThrottled('sfx/sponge_squish.wav', minGapMs: 90, volume: 0.48);
      case EngineEvent.fanWhoosh:
        _playThrottled('sfx/fan_whoosh.wav', minGapMs: 260, volume: 0.45);
      case EngineEvent.mopSwipe:
        _playThrottled('sfx/mop_swipe.wav', minGapMs: 120, volume: 0.5);
      case EngineEvent.quipRelief:
        _playThrottled('sfx/quip_relief.wav', minGapMs: 500, volume: 0.6);
      case EngineEvent.quipWoah:
        _playThrottled('sfx/quip_woah.wav', minGapMs: 220, volume: 0.6);
    }
  }

  void _playTargetHit(TargetKind? kind, {required bool isBullseye}) {
    final vol = isBullseye ? 0.54 : 0.42;
    switch (kind) {
      case TargetKind.campfire || TargetKind.hotSpring:
        _playThrottled('sfx/fire_hiss.wav', minGapMs: 95, volume: vol);
      case TargetKind.bottle:
        _playThrottled('sfx/bottle_glug.wav', minGapMs: 85, volume: vol);
      case TargetKind.bush:
        _playThrottled('sfx/bush_rustle.wav', minGapMs: 85, volume: vol);
      case TargetKind.bucket || TargetKind.trough:
        _playThrottled('sfx/metal_clang.wav', minGapMs: 85, volume: vol * 0.85);
      case TargetKind.basketballHoop:
        _playThrottled('sfx/swish_net.wav', minGapMs: 95, volume: vol);
      default:
        _playThrottled('sfx/splash_in.wav', minGapMs: 70, volume: vol);
    }
  }

  void _hapticDoubleSnap() {
    if (testMode || !hapticsEnabled) return;
    HapticFeedback.mediumImpact();
    Future.delayed(const Duration(milliseconds: 55), () {
      if (hapticsEnabled && !testMode) {
        HapticFeedback.lightImpact();
      }
    });
  }

  void playUiTap() {
    _playThrottled('sfx/ui_tap.wav', minGapMs: 45, volume: 0.5);
    if (hapticsEnabled && !testMode) {
      HapticFeedback.selectionClick();
    }
  }

  void _playThrottled(
    String assetPath, {
    required int minGapMs,
    double volume = 0.7,
  }) {
    if (testMode || !sfxEnabled || _pool.isEmpty) return;
    final now = DateTime.now();
    final prev = _lastPlayed[assetPath];
    if (prev != null && now.difference(prev).inMilliseconds < minGapMs) {
      return;
    }
    _lastPlayed[assetPath] = now;

    final player = _pool[_poolIndex % _pool.length];
    _poolIndex++;
    unawaited(() async {
      try {
        await player.setVolume(volume);
        await player.play(AssetSource(assetPath));
      } catch (_) {
        // Ignore audio device errors gracefully
      }
    }());
  }

  void _hapticLight() {
    if (testMode || !hapticsEnabled) return;
    HapticFeedback.lightImpact();
  }

  void _hapticMedium() {
    if (testMode || !hapticsEnabled) return;
    HapticFeedback.mediumImpact();
  }

  void _hapticHeavy() {
    if (testMode || !hapticsEnabled) return;
    HapticFeedback.heavyImpact();
  }

  Future<void> dispose() async {
    for (final p in _pool) {
      try {
        await p.dispose();
      } catch (_) {}
    }
    _pool.clear();
  }
}
