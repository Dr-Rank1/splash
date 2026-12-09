import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_soloud/flutter_soloud.dart';

import '../data/levels.dart';
import '../models/game_models.dart';

/// Music + ambience loops on flutter_soloud.
///
/// Missing `assets/music/*.ogg` and `assets/ambience/*.ogg` files are skipped
/// silently (same pattern as [SoundService]). Safe to run with an empty APK
/// audio pack.
class MusicService {
  MusicService({this.testMode = false});

  final bool testMode;

  double masterVolume = 1.0;
  double musicVolume = 1.0;
  double ambienceVolume = 1.0;

  final Map<String, AudioSource> _sources = {};
  bool _initialized = false;
  bool _paused = false;

  SoundHandle? _musicHandle;
  SoundHandle? _intensityHandle;
  SoundHandle? _ambienceHandle;
  String? _currentMusicKey;
  String? _currentAmbienceKey;

  double _musicGain = 1.0;
  double _intensityGain = 0.0;
  double _ambienceGain = 1.0;
  double _duck = 1.0;
  double _duckTarget = 1.0;
  double _crossfadeFrom = 1.0;
  double _crossfadeT = 1.0;
  static const double _crossfadeSec = 0.55;

  bool get isReady => _initialized && !testMode;

  Future<void> init() async {
    if (testMode || _initialized) return;
    try {
      if (!SoLoud.instance.isInitialized) {
        await SoLoud.instance.init();
      }
      _initialized = true;
      for (final key in _allAssetKeys) {
        try {
          _sources[key] = await SoLoud.instance.loadAsset(key);
        } catch (_) {
          // Optional pack — skip missing files.
        }
      }
    } catch (_) {
      _initialized = false;
    }
  }

  static const List<String> _musicKeys = [
    'assets/music/menu_loop.ogg',
    'assets/music/chapter_0.ogg',
    'assets/music/chapter_1.ogg',
    'assets/music/chapter_2.ogg',
    'assets/music/chapter_3.ogg',
    'assets/music/chapter_4.ogg',
    'assets/music/chapter_5.ogg',
    'assets/music/boss_loop.ogg',
    'assets/music/intensity_layer.ogg',
    'assets/music/win_stinger.ogg',
    'assets/music/fail_stinger.ogg',
  ];

  static List<String> get _ambienceKeys => LevelScene.values
      .map((s) => 'assets/ambience/${s.name}.ogg')
      .toList(growable: false);

  static List<String> get _allAssetKeys => [..._musicKeys, ..._ambienceKeys];

  void applyVolumes({
    required double master,
    required double music,
    required double ambience,
  }) {
    masterVolume = master.clamp(0.0, 1.0);
    musicVolume = music.clamp(0.0, 1.0);
    ambienceVolume = ambience.clamp(0.0, 1.0);
    _applyHandleVolumes();
  }

  double get _musicBus => masterVolume * musicVolume * _duck;
  double get _ambienceBus => masterVolume * ambienceVolume * _duck;

  void playMenu() {
    _playMusicLoop('assets/music/menu_loop.ogg');
    stopAmbience();
    setIntensity(false);
  }

  /// Starts chapter or boss loop for a campaign/mode stage.
  void playForLevel({
    required int levelIndex,
    required LevelScene scene,
    required bool isBoss,
  }) {
    final key = isBoss
        ? 'assets/music/boss_loop.ogg'
        : 'assets/music/chapter_${LevelCatalog.chapterIndexForLevel(levelIndex).clamp(0, LevelCatalog.chapterCount - 1)}.ogg';
    _playMusicLoop(key);
    playAmbience(scene);
  }

  void playAmbience(LevelScene scene) {
    final key = 'assets/ambience/${scene.name}.ogg';
    if (_currentAmbienceKey == key &&
        _ambienceHandle != null &&
        _isValid(_ambienceHandle)) {
      return;
    }
    _stopHandle(_ambienceHandle);
    _ambienceHandle = null;
    _currentAmbienceKey = key;
    final source = _sources[key];
    if (!isReady || source == null || _paused) return;
    try {
      _ambienceHandle = SoLoud.instance.play(
        source,
        volume: _ambienceBus * 0.22 * _ambienceGain,
        looping: true,
      );
    } catch (_) {
      _ambienceHandle = null;
    }
  }

  void stopAmbience() {
    _stopHandle(_ambienceHandle);
    _ambienceHandle = null;
    _currentAmbienceKey = null;
  }

  /// Intensity bed at combo ≥ 10 or blitz timer under 10 s.
  void setIntensity(bool active) {
    if (!active) {
      _intensityGain = 0;
      _stopHandle(_intensityHandle);
      _intensityHandle = null;
      return;
    }
    _intensityGain = 1.0;
    if (_intensityHandle != null && _isValid(_intensityHandle)) {
      _applyHandleVolumes();
      return;
    }
    final source = _sources['assets/music/intensity_layer.ogg'];
    if (!isReady || source == null || _paused) return;
    try {
      _intensityHandle = SoLoud.instance.play(
        source,
        volume: _musicBus * 0.55 * _intensityGain,
        looping: true,
      );
    } catch (_) {
      _intensityHandle = null;
    }
  }

  void updateGameplayCues({
    required int combo,
    double? blitzRemainingSec,
    required bool streamActive,
  }) {
    final urgentTimer =
        blitzRemainingSec != null && blitzRemainingSec < 10.0;
    setIntensity(combo >= 10 || urgentTimer);
    // Duck ambience while the stream loop is audible.
    _ambienceGain = streamActive ? 0.28 : 1.0;
    _applyHandleVolumes();
  }

  /// Briefly ducks music under win/fail stingers.
  void playStinger({required bool win}) {
    _duckTarget = 0.22;
    final key =
        win ? 'assets/music/win_stinger.ogg' : 'assets/music/fail_stinger.ogg';
    final source = _sources[key];
    if (!isReady || source == null) return;
    try {
      SoLoud.instance.play(source, volume: _musicBus * 0.9);
    } catch (_) {}
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      _duckTarget = 1.0;
    });
  }

  void pauseAll() {
    _paused = true;
    try {
      if (_musicHandle != null && _isValid(_musicHandle)) {
        SoLoud.instance.setPause(_musicHandle!, true);
      }
      if (_intensityHandle != null && _isValid(_intensityHandle)) {
        SoLoud.instance.setPause(_intensityHandle!, true);
      }
      if (_ambienceHandle != null && _isValid(_ambienceHandle)) {
        SoLoud.instance.setPause(_ambienceHandle!, true);
      }
    } catch (_) {}
  }

  void resumeAll() {
    _paused = false;
    try {
      if (_musicHandle != null && _isValid(_musicHandle)) {
        SoLoud.instance.setPause(_musicHandle!, false);
      }
      if (_intensityHandle != null && _isValid(_intensityHandle)) {
        SoLoud.instance.setPause(_intensityHandle!, false);
      }
      if (_ambienceHandle != null && _isValid(_ambienceHandle)) {
        SoLoud.instance.setPause(_ambienceHandle!, false);
      }
    } catch (_) {}
  }

  /// Advance crossfade / duck envelopes (call from a screen ticker).
  void tick(double dt) {
    if (_crossfadeT < 1.0) {
      _crossfadeT = math.min(1.0, _crossfadeT + dt / _crossfadeSec);
      _musicGain = _crossfadeFrom + (1.0 - _crossfadeFrom) * _crossfadeT;
    }
    if ((_duck - _duckTarget).abs() > 0.01) {
      _duck += (_duckTarget - _duck) * math.min(1.0, dt * 4.0);
    } else {
      _duck = _duckTarget;
    }
    _applyHandleVolumes();
  }

  void _playMusicLoop(String key) {
    if (_currentMusicKey == key &&
        _musicHandle != null &&
        _isValid(_musicHandle)) {
      return;
    }
    _stopHandle(_musicHandle);
    _musicHandle = null;
    _currentMusicKey = key;
    _crossfadeFrom = 0.0;
    _crossfadeT = 0.0;
    _musicGain = 0.0;
    final source = _sources[key];
    if (!isReady || source == null || _paused) return;
    try {
      _musicHandle = SoLoud.instance.play(
        source,
        volume: 0,
        looping: true,
      );
      _applyHandleVolumes();
    } catch (_) {
      _musicHandle = null;
    }
  }

  void _applyHandleVolumes() {
    if (!isReady) return;
    try {
      if (_musicHandle != null && _isValid(_musicHandle)) {
        SoLoud.instance.setVolume(
          _musicHandle!,
          _musicBus * 0.72 * _musicGain,
        );
      }
      if (_intensityHandle != null && _isValid(_intensityHandle)) {
        SoLoud.instance.setVolume(
          _intensityHandle!,
          _musicBus * 0.55 * _intensityGain,
        );
      }
      if (_ambienceHandle != null && _isValid(_ambienceHandle)) {
        SoLoud.instance.setVolume(
          _ambienceHandle!,
          _ambienceBus * 0.22 * _ambienceGain,
        );
      }
    } catch (_) {}
  }

  bool _isValid(SoundHandle? h) {
    if (h == null) return false;
    try {
      return SoLoud.instance.getIsValidVoiceHandle(h);
    } catch (_) {
      return false;
    }
  }

  void _stopHandle(SoundHandle? h) {
    if (h == null || !isReady) return;
    try {
      if (SoLoud.instance.getIsValidVoiceHandle(h)) {
        unawaited(SoLoud.instance.stop(h));
      }
    } catch (_) {}
  }

  Future<void> dispose() async {
    _stopHandle(_musicHandle);
    _stopHandle(_intensityHandle);
    _stopHandle(_ambienceHandle);
    _musicHandle = null;
    _intensityHandle = null;
    _ambienceHandle = null;
    if (!_initialized) return;
    try {
      for (final s in _sources.values) {
        await SoLoud.instance.disposeSource(s);
      }
      _sources.clear();
    } catch (_) {}
  }
}
