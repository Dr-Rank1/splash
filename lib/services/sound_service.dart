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
      for (var i = 0; i < 6; i++) {
        final player = AudioPlayer();
        await player.setReleaseMode(ReleaseMode.stop);
        _pool.add(player);
      }
    } catch (_) {
      // Safe no-op on unsupported test/headless environments
    }
  }

  void handleEngineEvent(EngineEvent event) {
    switch (event) {
      case EngineEvent.splashIn:
        _playThrottled('sfx/splash_in.wav', minGapMs: 75, volume: 0.42);
      case EngineEvent.bullseyeHit:
        _playThrottled('sfx/splash_in.wav', minGapMs: 65, volume: 0.56);
        _hapticLight();
      case EngineEvent.rimClink:
        _playThrottled('sfx/rim_clink.wav', minGapMs: 85, volume: 0.55);
        _hapticLight();
      case EngineEvent.floorSplat:
        _playThrottled('sfx/floor_splat.wav', minGapMs: 110, volume: 0.45);
      case EngineEvent.lidFlipped:
        _playThrottled('sfx/lid_flip.wav', minGapMs: 80, volume: 0.78);
        _hapticMedium();
      case EngineEvent.physicsShifted:
        _playThrottled('sfx/shift_alert.wav', minGapMs: 400, volume: 0.7);
        _hapticMedium();
      case EngineEvent.levelWon:
        _playThrottled('sfx/flush_win.wav', minGapMs: 300, volume: 0.85);
        _hapticMedium();
      case EngineEvent.attemptFailed:
        _playThrottled('sfx/fail_buzz.wav', minGapMs: 300, volume: 0.75);
        _hapticHeavy();
    }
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
