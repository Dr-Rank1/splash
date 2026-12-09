import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:vibration/vibration.dart';

import '../models/game_models.dart';

/// Low-latency C++ SoLoud audio engine (`flutter_soloud`) with pitch-reactive
/// continuous flow sound, combo chimes, pitch micro-variation, and haptics.
class SoundService {
  SoundService({this.testMode = false});

  final bool testMode;
  bool sfxEnabled = true;
  bool hapticsEnabled = true;
  double masterVolume = 1.0;
  double sfxVolume = 1.0;
  HapticIntensity hapticIntensity = HapticIntensity.normal;

  final Map<String, AudioSource> _sources = {};
  final Map<String, DateTime> _lastPlayed = {};
  final math.Random _rng = math.Random(42);
  SoundHandle? _streamHandle;
  bool _initialized = false;
  bool _hasVibrator = false;
  bool _hasAmplitude = false;
  DateTime? _lastLightHaptic;

  static const List<String> _preloadKeys = [
    'assets/sfx/ui_tap.wav',
    'assets/sfx/splash_in.wav',
    'assets/sfx/rim_clink.wav',
    'assets/sfx/floor_splat.wav',
    'assets/sfx/lid_flip.wav',
    'assets/sfx/shift_alert.wav',
    'assets/sfx/flush_win.wav',
    'assets/sfx/fail_buzz.wav',
    'assets/sfx/bumper_boing.wav',
    'assets/sfx/coin_ping.wav',
    'assets/sfx/wheel_tick.wav',
    'assets/sfx/quiet_shh.wav',
    'assets/sfx/wake_alarm.wav',
    'assets/sfx/metal_clang.wav',
    'assets/sfx/portal_warp.wav',
    'assets/sfx/ice_crack.wav',
    'assets/sfx/bubble_pop.wav',
    'assets/sfx/sensor_zap.wav',
    'assets/sfx/sponge_squish.wav',
    'assets/sfx/fan_whoosh.wav',
    'assets/sfx/mop_swipe.wav',
    'assets/sfx/fire_hiss.wav',
    'assets/sfx/bottle_glug.wav',
    'assets/sfx/bush_rustle.wav',
    'assets/sfx/swish_net.wav',
    'assets/sfx/quip_relief.wav',
    'assets/sfx/quip_woah.wav',
    'assets/sfx/combo_break_tsk.wav',
    'assets/sfx/chime_0.wav',
    'assets/sfx/chime_1.wav',
    'assets/sfx/chime_2.wav',
    'assets/sfx/chime_3.wav',
    'assets/sfx/chime_4.wav',
    'assets/sfx/chime_5.wav',
  ];

  void applyVolumes({
    required double master,
    required double sfx,
  }) {
    masterVolume = master.clamp(0.0, 1.0);
    sfxVolume = sfx.clamp(0.0, 1.0);
    _applyStreamVolume();
  }

  double get _sfxBus => masterVolume * sfxVolume;

  double get _hapticScale => switch (hapticIntensity) {
        HapticIntensity.off => 0.0,
        HapticIntensity.low => 0.45,
        HapticIntensity.normal => 1.0,
        HapticIntensity.strong => 1.35,
      };

  Future<void> init() async {
    if (testMode || _initialized) return;
    try {
      if (!SoLoud.instance.isInitialized) {
        await SoLoud.instance.init();
      }
      _initialized = true;
      try {
        _hasVibrator = await Vibration.hasVibrator();
        _hasAmplitude = await Vibration.hasAmplitudeControl();
      } catch (_) {}
      for (final key in _preloadKeys) {
        try {
          _sources[key] = await SoLoud.instance.loadAsset(key);
        } catch (_) {
          // Skip missing or unloadable optional asset cleanly
        }
      }
    } catch (_) {
      _initialized = false;
    }
  }

  /// Dynamically modulates continuous pressurized stream sound with pitch & pressure.
  void updateStreamFlow(
    bool active, {
    double pressure = 1.0,
    int combo = 0,
  }) {
    if (testMode || !_initialized || !sfxEnabled || !active) {
      stopStreamFlow();
      return;
    }
    final source = _sources['assets/sfx/quiet_shh.wav'];
    if (source == null) return;
    try {
      if (_streamHandle == null ||
          !SoLoud.instance.getIsValidVoiceHandle(_streamHandle!)) {
        _streamHandle = SoLoud.instance.play(
          source,
          volume: 0.12 * _sfxBus,
          looping: true,
        );
      }
      final pitch = (0.78 + pressure * 0.34 + (combo.clamp(0, 15) * 0.015))
          .clamp(0.70, 1.55);
      final vol = (0.08 + pressure * 0.11).clamp(0.05, 0.24) * _sfxBus;
      SoLoud.instance.setRelativePlaySpeed(_streamHandle!, pitch);
      SoLoud.instance.setVolume(_streamHandle!, vol);
    } catch (_) {
      _streamHandle = null;
    }
  }

  void _applyStreamVolume() {
    final handle = _streamHandle;
    if (handle == null || !_initialized) return;
    try {
      if (SoLoud.instance.getIsValidVoiceHandle(handle)) {
        SoLoud.instance.setVolume(handle, 0.14 * _sfxBus);
      }
    } catch (_) {}
  }

  void stopStreamFlow() {
    final handle = _streamHandle;
    _streamHandle = null;
    if (testMode || !_initialized || handle == null) return;
    try {
      if (SoLoud.instance.getIsValidVoiceHandle(handle)) {
        unawaited(SoLoud.instance.stop(handle));
      }
    } catch (_) {}
  }

  /// Applies subtle C++ SoLoud Freeverb & underwater Biquad DSP per stage scene.
  void setRoomAcoustics(LevelScene? scene) {
    if (testMode || !_initialized) return;
    final reverberant = switch (scene) {
      LevelScene.bathroom ||
      LevelScene.restroom ||
      LevelScene.palace ||
      LevelScene.aquarium ||
      LevelScene.submarine ||
      LevelScene.stadium ||
      LevelScene.courtyard =>
        true,
      _ => false,
    };
    final underwater =
        scene == LevelScene.aquarium || scene == LevelScene.submarine;
    final cosmicEcho = switch (scene) {
      LevelScene.moon ||
      LevelScene.alley ||
      LevelScene.volcano ||
      LevelScene.stadium =>
        true,
      _ => false,
    };
    try {
      final reverb = SoLoud.instance.filters.freeverbFilter;
      if (reverberant) {
        if (!reverb.isActive) reverb.activate();
        reverb.wet.value = 0.24;
        reverb.roomSize.value = scene == LevelScene.palace ||
                scene == LevelScene.stadium
            ? 0.78
            : 0.48;
        reverb.damp.value = 0.52;
      } else {
        if (reverb.isActive) reverb.deactivate();
      }
      final biquad = SoLoud.instance.filters.biquadResonantFilter;
      if (underwater) {
        if (!biquad.isActive) biquad.activate();
        biquad.type.value = 0.0; // Lowpass muffled aquatic audio
        biquad.frequency.value = 950.0;
        biquad.resonance.value = 1.6;
        biquad.wet.value = 0.72;
      } else {
        if (biquad.isActive) biquad.deactivate();
      }
      final echo = SoLoud.instance.filters.echoFilter;
      if (cosmicEcho) {
        if (!echo.isActive) echo.activate();
        echo.delay.value = 0.16;
        echo.decay.value = 0.28;
        echo.wet.value = 0.22;
      } else {
        if (echo.isActive) echo.deactivate();
      }
    } catch (_) {}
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
          _playThrottled(
            'assets/sfx/chime_$noteIdx.wav',
            minGapMs: 70,
            volume: 0.48,
            pitch: 1.0 + (comboStreak.clamp(0, 12) * 0.012),
          );
        } else {
          _playTargetHit(targetKind, isBullseye: true);
        }
        _hapticMedium();
      case EngineEvent.rimClink:
        _playThrottled(
          'assets/sfx/rim_clink.wav',
          minGapMs: 80,
          volume: 0.52,
          jitterPitch: true,
        );
        _hapticLight();
      case EngineEvent.floorSplat:
        _playThrottled(
          'assets/sfx/floor_splat.wav',
          minGapMs: 105,
          volume: 0.42,
          jitterPitch: true,
        );
      case EngineEvent.lidFlipped:
        _playThrottled('assets/sfx/lid_flip.wav', minGapMs: 80, volume: 0.78);
        _hapticDoubleSnap();
      case EngineEvent.physicsShifted:
        _playThrottled('assets/sfx/shift_alert.wav', minGapMs: 400, volume: 0.7);
        _hapticMedium();
      case EngineEvent.levelWon:
        stopStreamFlow();
        _playThrottled('assets/sfx/flush_win.wav', minGapMs: 300, volume: 0.92);
        _hapticHeavy();
      case EngineEvent.attemptFailed:
        stopStreamFlow();
        _playThrottled('assets/sfx/fail_buzz.wav', minGapMs: 300, volume: 0.75);
        _hapticHeavy();
      case EngineEvent.bumperHit:
        _playThrottled(
          'assets/sfx/bumper_boing.wav',
          minGapMs: 75,
          volume: 0.62,
          jitterPitch: true,
        );
        _hapticMedium();
      case EngineEvent.coinPickup:
        _playThrottled('assets/sfx/coin_ping.wav', minGapMs: 110, volume: 0.78);
        _hapticDoubleSnap();
      case EngineEvent.wheelSpun:
        _playThrottled(
          'assets/sfx/wheel_tick.wav',
          minGapMs: 85,
          volume: 0.5,
          jitterPitch: true,
        );
        _hapticLight();
      case EngineEvent.stealthQuiet:
        _playThrottled('assets/sfx/quiet_shh.wav', minGapMs: 95, volume: 0.34);
        _hapticLight();
      case EngineEvent.sleeperWoke:
        stopStreamFlow();
        _playThrottled('assets/sfx/wake_alarm.wav', minGapMs: 400, volume: 0.85);
        _hapticHeavy();
      case EngineEvent.blockerHit:
        _playThrottled(
          'assets/sfx/metal_clang.wav',
          minGapMs: 100,
          volume: 0.55,
          jitterPitch: true,
        );
        _hapticMedium();
      case EngineEvent.portalWarp:
        _playThrottled('assets/sfx/portal_warp.wav', minGapMs: 110, volume: 0.65);
        _hapticLight();
      case EngineEvent.iceCrack:
        _playThrottled(
          'assets/sfx/ice_crack.wav',
          minGapMs: 80,
          volume: 0.62,
          jitterPitch: true,
        );
        _hapticLight();
      case EngineEvent.bubblePop:
        _playThrottled(
          'assets/sfx/bubble_pop.wav',
          minGapMs: 80,
          volume: 0.68,
          jitterPitch: true,
        );
        _hapticLight();
      case EngineEvent.sensorZap:
        _playThrottled('assets/sfx/sensor_zap.wav', minGapMs: 180, volume: 0.72);
        _hapticDoubleSnap();
      case EngineEvent.spongeSquish:
        _playThrottled('assets/sfx/sponge_squish.wav', minGapMs: 90, volume: 0.48);
      case EngineEvent.fanWhoosh:
        _playThrottled('assets/sfx/fan_whoosh.wav', minGapMs: 260, volume: 0.45);
      case EngineEvent.mopSwipe:
        _playThrottled('assets/sfx/mop_swipe.wav', minGapMs: 120, volume: 0.5);
      case EngineEvent.quipRelief:
        _playThrottled('assets/sfx/quip_relief.wav', minGapMs: 500, volume: 0.6);
      case EngineEvent.quipWoah:
        _playThrottled('assets/sfx/quip_woah.wav', minGapMs: 220, volume: 0.6);
    }
  }

  void _playTargetHit(TargetKind? kind, {required bool isBullseye}) {
    final vol = isBullseye ? 0.54 : 0.42;
    switch (kind) {
      case TargetKind.campfire || TargetKind.hotSpring:
        _playThrottled('assets/sfx/fire_hiss.wav', minGapMs: 90, volume: vol, jitterPitch: true);
      case TargetKind.bottle:
        _playThrottled('assets/sfx/bottle_glug.wav', minGapMs: 80, volume: vol, jitterPitch: true);
      case TargetKind.bush:
        _playThrottled('assets/sfx/bush_rustle.wav', minGapMs: 80, volume: vol, jitterPitch: true);
      case TargetKind.bucket || TargetKind.trough:
        _playThrottled('assets/sfx/metal_clang.wav', minGapMs: 80, volume: vol * 0.85, jitterPitch: true);
      case TargetKind.basketballHoop:
        _playThrottled('assets/sfx/swish_net.wav', minGapMs: 90, volume: vol);
      default:
        _playThrottled('assets/sfx/splash_in.wav', minGapMs: 65, volume: vol, jitterPitch: true);
    }
  }

  void _hapticDoubleSnap() {
    if (!_hapticsLive) return;
    if (_hasVibrator) {
      unawaited(
        Vibration.vibrate(
          pattern: const [0, 22, 42, 28],
          intensities: _hasAmplitude
              ? [0, _scaledAmp(140), 0, _scaledAmp(220)]
              : const [],
        ),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    Future.delayed(const Duration(milliseconds: 55), () {
      if (_hapticsLive) {
        HapticFeedback.lightImpact();
      }
    });
  }

  void playUiTap() {
    _playThrottled('assets/sfx/ui_tap.wav', minGapMs: 40, volume: 0.5, jitterPitch: true);
    if (_hapticsLive) {
      HapticFeedback.selectionClick();
    }
  }

  /// Soft non-punishing combo-break cue.
  void playComboBreakTsk() {
    _playThrottled(
      'assets/sfx/combo_break_tsk.wav',
      minGapMs: 220,
      volume: 0.28,
      pitch: 0.92,
    );
    if (_sources['assets/sfx/combo_break_tsk.wav'] == null) {
      _playThrottled(
        'assets/sfx/quiet_shh.wav',
        minGapMs: 220,
        volume: 0.16,
        pitch: 1.35,
      );
    }
  }

  void _playThrottled(
    String assetKey, {
    required int minGapMs,
    double volume = 0.7,
    double pitch = 1.0,
    bool jitterPitch = false,
  }) {
    if (testMode || !sfxEnabled || !_initialized) return;
    final now = DateTime.now();
    final prev = _lastPlayed[assetKey];
    if (prev != null && now.difference(prev).inMilliseconds < minGapMs) {
      return;
    }
    _lastPlayed[assetKey] = now;

    final source = _sources[assetKey];
    if (source == null) return;
    try {
      final handle =
          SoLoud.instance.play(source, volume: volume * _sfxBus);
      final effectivePitch =
          jitterPitch ? pitch * (0.93 + _rng.nextDouble() * 0.14) : pitch;
      if ((effectivePitch - 1.0).abs() > 0.01) {
        SoLoud.instance.setRelativePlaySpeed(handle, effectivePitch);
      }
    } catch (_) {
      // Ignore audio device errors gracefully
    }
  }

  bool get _hapticsLive =>
      !testMode && hapticsEnabled && hapticIntensity.enabled;

  int _scaledAmp(int base) =>
      (base * _hapticScale).round().clamp(1, 255);

  int _scaledMs(int base) =>
      (base * _hapticScale).round().clamp(8, 160);

  void _hapticLight() {
    if (!_hapticsLive) return;
    final now = DateTime.now();
    if (_lastLightHaptic != null &&
        now.difference(_lastLightHaptic!).inMilliseconds < 55) {
      return;
    }
    _lastLightHaptic = now;
    if (_hasVibrator && _hapticScale < 0.9) {
      unawaited(
        Vibration.vibrate(
          duration: _scaledMs(18),
          amplitude: _hasAmplitude ? _scaledAmp(90) : -1,
        ),
      );
      return;
    }
    HapticFeedback.lightImpact();
  }

  void _hapticMedium() {
    if (!_hapticsLive) return;
    if (_hasVibrator) {
      unawaited(
        Vibration.vibrate(
          duration: _scaledMs(36),
          amplitude: _hasAmplitude ? _scaledAmp(160) : -1,
        ),
      );
      return;
    }
    HapticFeedback.mediumImpact();
  }

  void _hapticHeavy() {
    if (!_hapticsLive) return;
    if (_hasVibrator) {
      unawaited(
        Vibration.vibrate(
          duration: _scaledMs(90),
          amplitude: _hasAmplitude ? _scaledAmp(230) : -1,
        ),
      );
      return;
    }
    HapticFeedback.heavyImpact();
  }

  Future<void> dispose() async {
    stopStreamFlow();
    if (!_initialized) return;
    try {
      for (final s in _sources.values) {
        await SoLoud.instance.disposeSource(s);
      }
      _sources.clear();
    } catch (_) {}
  }
}
