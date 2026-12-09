import 'dart:async';
import 'dart:math' as math;
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_joystick/flutter_joystick.dart';
import 'package:gamepads/gamepads.dart';
import 'package:newton_particles/newton_particles.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:toastification/toastification.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../aim/assist_profile.dart';
import '../aim/slingshot_math.dart';
import '../data/economy_config.dart';
import '../data/level_code.dart';
import '../data/levels.dart';
import '../challenge/challenge_codec.dart';
import '../live/live_services.dart';
import '../gauntlet/gauntlet_perks.dart';
import '../gauntlet/gauntlet_run.dart';
import '../ghost/input_tape.dart';
import '../engine/physics_engine.dart';
import '../studio/studio_level.dart';
import '../feel/character_mood.dart';
import '../feel/game_feel.dart';
import '../hud/hud_logic.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_ext.dart';
import '../meta/meta_progress.dart';
import '../models/game_models.dart';
import '../onboarding/coach_mark_controller.dart';
import '../onboarding/coach_mark_layer.dart';
import '../painters/backdrop_cache.dart';
import '../painters/bathroom_painter.dart';
import '../services/ad_service.dart';
import '../services/music_service.dart';
import '../services/quality_service.dart';
import '../services/shader_service.dart';
import '../services/share_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/game_hud_bus.dart';
import '../widgets/hud/conditions_strip.dart';
import '../widgets/hud/flow_cluster.dart';
import '../widgets/hud/hud_glass.dart';
import '../widgets/hud/meters_cluster.dart';
import '../widgets/hud/pause_lid_controls.dart';
import '../widgets/hud/stage_strip.dart';
import '../widgets/hud/supply_pouch_tray.dart';
import '../widgets/hud/top_right_hud.dart';
import '../widgets/juice/combo_announcer.dart';
import '../widgets/meta/level_up_dialog.dart';
import '../widgets/perf_overlay.dart';
import '../widgets/result_overlay.dart';
import '../widgets/gauntlet/gauntlet_perk_bar.dart';
import '../widgets/gauntlet/gauntlet_perk_pick.dart';
import '../widgets/gauntlet/gauntlet_summary.dart';
import '../ui/components/splash_toast.dart';

/// Main interactive gameplay screen with clean HUD, Supply Pouch, & Coins.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.mode,
    required this.initialLevelIndex,
    required this.progress,
    required this.soundService,
    this.musicService,
    required this.onProgressChanged,
    this.adService,
    this.shaderService,
    this.liveServices,
    this.onLevelWon,
    this.startTour = false,
    this.tutorialMode = false,
    this.onTutorialFinished,
    this.onTutorialSkipped,
    this.gauntletWeekly = false,
    this.raceGhost = false,
    this.timeAttack = false,
    this.challengeInvite,
    this.forcedSeed,
    this.studioLevel,
    this.studioVerify = false,
    this.onStudioVerified,
  });

  final GameMode mode;
  final int initialLevelIndex;
  final PlayerProgress progress;
  final SoundService soundService;
  final MusicService? musicService;
  final AdService? adService;
  final ShaderService? shaderService;
  final LiveServices? liveServices;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final ValueChanged<LevelResult>? onLevelWon;

  /// Legacy ShowcaseView HUD tour (How to Play kept Replay on the new path).
  final bool startTour;

  /// First-run / replay interactive coach-mark tutorial on stage 1.
  final bool tutorialMode;
  final VoidCallback? onTutorialFinished;
  final VoidCallback? onTutorialSkipped;

  /// When [mode] is gauntlet, use the ISO-week shared seed.
  final bool gauntletWeekly;

  /// Race a saved input-tape ghost (Medium/High quality only).
  final bool raceGhost;

  /// No patience drain; track best time + par medals.
  final bool timeAttack;

  /// Active Challenge-a-Friend invite (same seeded stage comparison).
  final ChallengeInvite? challengeInvite;

  /// Override physics RNG seed (challenge / taped ghost).
  final int? forcedSeed;

  /// Level Studio draft to play / verify.
  final StudioLevel? studioLevel;

  /// When true with [studioLevel], uses normal rules; win stores verify tape.
  final bool studioVerify;

  /// Called after a successful Verify clear with the updated draft.
  final ValueChanged<StudioLevel>? onStudioVerified;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const int _maxLives = 3;

  late Ticker _ticker;
  Duration? _lastTick;

  late LevelConfig _currentLevel;
  late PhysicsEngine _engine;
  late PlayerProgress _localProgress;
  final Stopwatch _playStopwatch = Stopwatch();
  late final GameHudBus _hud;
  late final BackdropCache _backdropCache;
  late final QualityService _quality;
  final ValueNotifier<int> _particleCount = ValueNotifier(0);

  GamePhase _phase = GamePhase.playing;
  int _lives = _maxLives;
  int _endlessStreak = 0;
  int _endlessScore = 0;
  GauntletRun? _gauntlet;
  bool _gauntletNewBest = false;
  double _blitzRemainingSec = 60.0;
  int _blitzCleared = 0;
  int _blitzCoinsEarned = 0;
  double _winSlowMoRemaining = 0.0;
  bool _pendingWinFinish = false;
  final GameFeelController _feel = GameFeelController();
  double _moodJoySec = 0.0;
  double _moodOopsSec = 0.0;

  // 2-Player Party state
  int _partyTurn = 1;
  LevelResult? _partyP1Result;
  String? _partyWaitingMsg;

  LevelResult? _lastResult;
  bool _isNewBestStars = false;
  bool _isNewBestAccuracy = false;
  int? _unlockedChapterIndex;
  bool _suppliesUsedThisRound = false;
  int _xpBefore = 0;
  int _xpGained = 0;

  double _surgeBannerSec = 0.0;
  bool _pouchOpen = false;
  String? _activeGadgetTip;
  SupplyKind? _flyingSupply;
  final GlobalKey _metersKey = GlobalKey();
  final GlobalKey _pouchKey = GlobalKey();
  final CoachMarkController _coach = CoachMarkController();
  double _aimBaselineAngle = 0;
  double _aimBaselineForce = 0.5;
  bool _coachWasActive = false;

  int _failsOnCurrentStage = 0;

  InputRecorder? _inputRecorder;
  PhysicsEngine? _ghostEngine;
  GhostDriver? _ghostDriver;
  bool? _recFlow;
  bool? _recLid;
  int _runSeed = 0;
  int _timeAttackMedalEarned = 0;
  bool _assistPromptShown = false;
  bool _showHintChip = false;
  List<Offset>? _hintArc;
  Timer? _hintTimer;
  Offset? _slingshotStart;
  Offset? _slingshotPull;
  double _lastSlingForceRatio = 0;
  Offset? _gestureStartScreen;
  Offset? _gestureLastScreen;
  bool _slingshotArmed = false;
  StreamSubscription<AccelerometerEvent>? _accelSub;
  double _tiltBaseline = 0.0;
  bool _hasTiltBaseline = false;

  bool _sandboxOpen = true;
  int _sandboxWorldIndex = 1;
  PhysicsParams _sandboxParams = const PhysicsParams(
    density: 1.0,
    thrust: 1.0,
    spread: 0.12,
    draft: 0.0,
    grogginess: 0.0,
  );
  final List<BumpCircle> _sandboxBumpers = [];
  final List<BounceSurface> _sandboxMirrors = [];
  final List<PhysicsPropSpec> _sandboxProps = [];
  final List<BouncePad> _sandboxBouncePads = [];
  final List<SplitterPrism> _sandboxSplitters = [];
  final List<SlowMoBubbleZone> _sandboxSlowMo = [];
  final List<WindTunnel> _sandboxWindTunnels = [];
  bool _sandboxSightOn = true;

  bool _directKnobDrag = false;
  Offset? _dragLastScreen;
  Size _canvasSize = const Size(800, 450);

  final Set<LogicalKeyboardKey> _heldKeys = {};
  final FocusNode _focusNode = FocusNode();
  Offset _joystickDelta = Offset.zero;
  StreamSubscription<NormalizedGamepadEvent>? _gamepadSub;
  Offset _gamepadStick = Offset.zero;
  double _gamepadPressureAxis = 0.0;

  bool _tourRegistered = false;
  final GlobalKey _tourTelemetryKey = GlobalKey();
  final GlobalKey _tourBadgeKey = GlobalKey();
  final GlobalKey _tourMetersKey = GlobalKey();
  final GlobalKey _tourFlowKey = GlobalKey();

  Widget _wrapTour(
    GlobalKey key,
    String title,
    String description,
    Widget child,
  ) {
    if (!_tourRegistered) return child;
    return Showcase(
      key: key,
      title: title,
      description: description,
      tooltipBackgroundColor: AppColors.surface,
      textColor: AppColors.ink,
      targetPadding: const EdgeInsets.all(4),
      child: child,
    );
  }

  void _startTutorialCoach() {
    final l10n = context.l10n;
    final hand = switch (_localProgress.aimScheme) {
      AimScheme.tapToAim => CoachMarkHandGesture.tap,
      AimScheme.slingshot => CoachMarkHandGesture.aimPull,
      AimScheme.knob => CoachMarkHandGesture.aimPull,
      AimScheme.joystick => CoachMarkHandGesture.aimPull,
    };
    _aimBaselineAngle = _engine.aimAngleDeg;
    _aimBaselineForce = _engine.aimForce;
    _coach.start([
      CoachMarkStep(
        id: 'aim',
        title: l10n.onboardingCoachAimTitle,
        body: l10n.onboardingCoachAimBody,
        handGesture: hand,
        advanceOn: CoachMarkEvent.aimChanged,
      ),
      CoachMarkStep(
        id: 'flow',
        title: l10n.onboardingCoachFlowTitle,
        body: l10n.onboardingCoachFlowBody,
        targetKey: _tourFlowKey,
        handGesture: CoachMarkHandGesture.tap,
        advanceOn: CoachMarkEvent.flowStarted,
      ),
      CoachMarkStep(
        id: 'bullseye',
        title: l10n.onboardingCoachBullseyeTitle,
        body: l10n.onboardingCoachBullseyeBody,
        advanceOn: CoachMarkEvent.bullseyeHit,
      ),
      CoachMarkStep(
        id: 'success',
        title: l10n.onboardingCoachSuccessTitle,
        body: l10n.onboardingCoachSuccessBody,
        advanceOn: CoachMarkEvent.levelWon,
      ),
    ]);
  }

  void _flushPlayTime() {
    final secs = _playStopwatch.elapsed.inSeconds;
    if (secs <= 0) return;
    _playStopwatch.reset();
    if (_phase == GamePhase.playing || _phase == GamePhase.paused) {
      _playStopwatch.start();
    }
    final updated = _localProgress.copyWith(
      totalPlaySeconds: _localProgress.totalPlaySeconds + secs,
    );
    _localProgress = updated;
    widget.onProgressChanged(updated);
  }

  void _publishLiveWin(
    PlayerProgress updated,
    LevelResult res,
    List<AchievementId> newlyUnlocked,
  ) {
    final live = widget.liveServices;
    if (live == null) return;
    live.telemetry.levelEnd(
      level: res.levelIndex,
      mode: widget.mode.name,
      win: true,
      stars: res.stars,
      timeSec: res.elapsedSec,
    );
    live.sync.scheduleUpload(updated);
    final boards = live.leaderboards;
    switch (widget.mode) {
      case GameMode.endless:
        unawaited(boards.submitEndless(updated.endlessBestScore));
      case GameMode.blitz:
        unawaited(boards.submitBlitz(updated.blitzBestCount));
      case GameMode.bossRush:
        unawaited(boards.submitBossRush(updated.bossRushBest));
      case GameMode.gauntlet:
        if (widget.gauntletWeekly) {
          unawaited(
            boards.submitWeeklyGauntlet(updated.weeklyGauntletBestDepth),
          );
        }
      case GameMode.daily:
        final score =
            (res.stars * 10000) + (res.accuracy * 1000).round() + res.score;
        if (score > updated.dailyBestScore) {
          final next = updated.copyWith(dailyBestScore: score);
          _localProgress = next;
          widget.onProgressChanged(next);
          unawaited(boards.submitDaily(score));
        } else {
          unawaited(boards.submitDaily(score));
        }
      default:
        break;
    }
    for (final id in newlyUnlocked) {
      unawaited(boards.unlockAchievement(id));
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _localProgress = widget.progress;
    _playStopwatch.start();
    _hud = GameHudBus();
    _backdropCache = BackdropCache();
    _quality = QualityService(preference: _localProgress.graphicsQuality);
    if (widget.mode == GameMode.gauntlet) {
      _gauntlet = widget.gauntletWeekly
          ? GauntletRun.weekly()
          : GauntletRun.fresh();
      _lives = _gauntlet!.startingLives;
    } else if (widget.studioVerify) {
      _lives = 1;
    } else {
      _lives = widget.mode == GameMode.bossRush ? 5 : _maxLives;
    }
    _hud.setLives(_lives);
    _currentLevel = _prepareLevel(_buildLevel(widget.initialLevelIndex));
    _runSeed = _resolveRunSeed(_currentLevel);
    _engine = _createEngine(_currentLevel, seed: _runSeed);
    _applyQualityCaps();
    _quality.beginRoundSample();
    _restoreLastAimIfSaved(_currentLevel.index);
    _beginInputRecording();
    _setupRaceGhost();
    _refreshGadgetTip();
    _ticker = createTicker(_onTick)..start();
    _initTiltControlIfEnabled();
    _initGamepadSupport();
    _syncLevelAudio();
    if (widget.startTour &&
        !widget.tutorialMode &&
        !widget.soundService.testMode) {
      _tourRegistered = true;
      ShowcaseView.register(
        scope: 'game_tour',
        disableBarrierInteraction: false,
        disableMovingAnimation: _localProgress.reducedMotion,
        disableScaleAnimation: _localProgress.reducedMotion,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          ShowcaseView.getNamed('game_tour').startShowCase([
            _tourTelemetryKey,
            _tourBadgeKey,
            _tourMetersKey,
            _tourFlowKey,
          ]);
        } catch (_) {}
      });
    }
    _coach.addListener(_onCoachChanged);
    if (widget.tutorialMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _startTutorialCoach();
      });
    }
    unawaited(() async {
      try {
        await WakelockPlus.enable();
      } catch (_) {}
    }());
  }

  void _restoreLastAimIfSaved(int levelIndex) {
    if (!_localProgress.rememberLastAim) return;
    final saved = _localProgress.lastAimByLevel[levelIndex];
    if (saved != null && saved.length >= 2) {
      _engine.setAim(angleDeg: saved[0], force: saved[1]);
    }
  }

  void _initTiltControlIfEnabled() {
    if (!_localProgress.tiltToAim) return;
    try {
      _accelSub = accelerometerEventStream().listen(
        (event) {
          if (_phase != GamePhase.playing || !mounted) return;
          // In landscape, event.x reflects vertical tilt pitch on phones
          if (!_hasTiltBaseline) {
            _tiltBaseline = event.x;
            _hasTiltBaseline = true;
            return;
          }
          final delta = (event.x - _tiltBaseline).clamp(-4.5, 4.5);
          if (delta.abs() > 0.25) {
            final sens = _localProgress.aimSensitivity.clamp(0.5, 2.0);
            final target = _engine.aimAngleDeg + delta * 0.65 * sens;
            final smooth = _localProgress.aimSmoothing.clamp(0.0, 1.0);
            final t = (1.0 - smooth * 0.85).clamp(0.12, 1.0);
            _engine.setAim(
              angleDeg: _engine.aimAngleDeg +
                  (target - _engine.aimAngleDeg) * t,
            );
          }
        },
        onError: (_) {},
      );
    } catch (_) {
      // Safe fallback on desktop/test environments without sensors
    }
  }

  void _initGamepadSupport() {
    if (widget.soundService.testMode) return;
    try {
      _gamepadSub = Gamepads.normalizedEvents.listen(
        _handleGamepadEvent,
        onError: (_) {},
      );
    } catch (_) {
      // Ignore platforms or sandboxes without controller bridge
    }
  }

  void _handleGamepadEvent(NormalizedGamepadEvent event) {
    if (!mounted) return;
    if (event.axis != null) {
      final v = event.value.abs() < 0.14 ? 0.0 : event.value;
      switch (event.axis!) {
        case GamepadAxis.leftStickX:
          _gamepadStick = Offset(v, _gamepadStick.dy);
        case GamepadAxis.leftStickY:
          _gamepadStick = Offset(_gamepadStick.dx, v);
        case GamepadAxis.rightStickY:
          _gamepadPressureAxis = v;
        case GamepadAxis.rightTrigger:
          if (_phase == GamePhase.playing) {
            final active = event.value > 0.28;
            if (_engine.burstMode) {
              _engine.isChargingBurst = active;
            } else {
              _engine.isFlowing = active;
            }
          }
        case GamepadAxis.rightStickX:
        case GamepadAxis.leftTrigger:
          break;
      }
      return;
    }

    final pressed = event.value > 0.5;
    switch (event.button!) {
      case GamepadButton.a:
      case GamepadButton.rightTrigger:
        if (_phase == GamePhase.playing) {
          setState(() {
            if (_engine.burstMode) {
              if (!pressed && _engine.isChargingBurst) {
                _engine.fireChargedBurst();
              } else {
                _engine.isChargingBurst = pressed;
              }
            } else {
              _engine.isFlowing = pressed;
            }
          });
        }
      case GamepadButton.x:
      case GamepadButton.y:
        if (pressed && _phase == GamePhase.playing) {
          _engine.toggleLid();
        }
      case GamepadButton.b:
        if (pressed && _phase == GamePhase.playing) {
          _retryAttempt();
        }
      case GamepadButton.start:
        if (pressed && widget.mode != GameMode.sandbox) {
          setState(() {
            _phase = _phase == GamePhase.playing
                ? GamePhase.paused
                : GamePhase.playing;
          });
        }
      default:
        break;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      widget.musicService?.pauseAll();
      if (_phase == GamePhase.playing && widget.mode != GameMode.sandbox) {
        setState(() {
          _engine.isFlowing = false;
          _phase = GamePhase.paused;
        });
      }
    } else if (state == AppLifecycleState.resumed) {
      widget.musicService?.resumeAll();
    }
  }

  @override
  void dispose() {
    _flushPlayTime();
    unawaited(() async {
      try {
        await WakelockPlus.disable();
      } catch (_) {}
    }());
    widget.soundService.stopStreamFlow();
    widget.soundService.setRoomAcoustics(null);
    widget.musicService?.playMenu();
    if (_tourRegistered) {
      try {
        ShowcaseView.getNamed('game_tour').unregister();
      } catch (_) {}
    }
    _quality.endRoundSample();
    _quality.dispose();
    _engine.dispose();
    _backdropCache.dispose();
    _hud.dispose();
    _particleCount.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _accelSub?.cancel();
    _gamepadSub?.cancel();
    _ticker.dispose();
    _focusNode.dispose();
    _hintTimer?.cancel();
    _coach.removeListener(_onCoachChanged);
    _coach.dispose();
    super.dispose();
  }

  void _onCoachChanged() {
    final active = _coach.isActive;
    if (_coachWasActive &&
        !active &&
        !widget.tutorialMode &&
        _activeGadgetTip != null) {
      final tip = _activeGadgetTip!;
      final updated = _localProgress.copyWith(
        seenGadgetTips: {..._localProgress.seenGadgetTips, tip},
      );
      _localProgress = updated;
      widget.onProgressChanged(updated);
      _activeGadgetTip = null;
      _refreshGadgetTip();
    }
    _coachWasActive = active;
  }

  void _applyQualityCaps() {
    _engine.burstCap = _quality.burstCap();
    _engine.rippleCap = _quality.rippleCap();
    _engine.decalCap = _quality.decalCap();
  }

  void _syncHudNotifiers() {
    _hud.syncFromEngine(
      bowlFillValue: _engine.bowlFill,
      secondaryFillValue: _engine.secondaryFill,
      bladderValue: _engine.bladder,
      messRatioValue: _engine.messRatio,
      patienceValue: _engine.patience,
      stealthNoiseValue: _engine.noiseLevel,
      comboValue: _engine.comboStreak,
      angleValue: _engine.aimAngleDeg,
      forceValue: _engine.aimForce,
      flowing: _engine.isFlowing,
      lid: _engine.lidOpen,
      surgeBannerSec: _surgeBannerSec,
      p1Fill: widget.mode == GameMode.splitDuel ? _engine.p1DuelFill : null,
      p2Fill: widget.mode == GameMode.splitDuel ? _engine.p2DuelFill : null,
    );
    _hud.setLives(_lives);
    _hud.setEndlessScore(_endlessScore);
    if (widget.mode == GameMode.blitz) {
      _hud.setBlitz(remaining: _blitzRemainingSec, cleared: _blitzCleared);
    }
    final pc = _engine.particles.length;
    if (_particleCount.value != pc) _particleCount.value = pc;
  }

  int _endlessBaseLevelIndex(int streakIndex, {int? seed}) {
    final rng = math.Random((seed ?? 9173) + streakIndex * 7919);
    return LevelCatalog.campaign[rng.nextInt(LevelCatalog.campaign.length)]
        .index;
  }

  String _wheelPrizeLabel(AppLocalizations l10n, BonusWheelPrize prize) {
    return switch (prize) {
      BonusWheelPrize.coins15 => l10n.wheelPrizeCoins15,
      BonusWheelPrize.coins30 => l10n.wheelPrizeCoins30,
      BonusWheelPrize.coins50 => l10n.wheelPrizeCoins50,
      BonusWheelPrize.extraTime => l10n.wheelPrizeExtraTime,
      BonusWheelPrize.steadyHand => l10n.wheelPrizeSteadyHand,
      BonusWheelPrize.reserveTank => l10n.wheelPrizeReserveTank,
    };
  }

  String? _localizedHint(AppLocalizations l10n) {
    final idx = _currentLevel.index;
    return switch (widget.mode) {
      GameMode.campaignSingle || GameMode.classicSurvival => () {
          final h = l10n.levelHint(idx);
          return h.isNotEmpty ? h : _currentLevel.hint;
        }(),
      GameMode.stealth => l10n.stealthHint,
      GameMode.daily => l10n.dailyHint,
      GameMode.splitDuel => l10n.duelHint,
      GameMode.blitz => l10n.blitzSubtitle,
      GameMode.burstPuzzle => switch (((idx - 1) % 3) + 1) {
          1 => l10n.burst1Hint,
          2 => l10n.burst2Hint,
          _ => l10n.burst3Hint,
        },
      // Procedural modes: avoid English LevelCatalog fallbacks in the HUD.
      _ => null,
    };
  }

  String _hudBadgeLabel(AppLocalizations l10n) {
    final level = _currentLevel;
    return switch (widget.mode) {
      GameMode.sandbox => l10n.labTitle(l10n.worldLabel(_sandboxWorldIndex)),
      GameMode.endless => l10n.endlessBadge(
          level.index,
          _hud.endlessScore.value,
        ),
      GameMode.blitz => l10n.blitzBadge(
          _hud.blitzCleared.value,
          (_hud.blitzRemaining.value).ceil(),
        ),
      GameMode.daily => () {
          final now = DateTime.now();
          final daySeed = now.year * 10000 + now.month * 100 + now.day;
          final dateStr = '${now.month}/${now.day}';
          final worldIdx = (daySeed % 24) + 1;
          return l10n.dailyHudPrefix(
            l10n.dailyTitle(dateStr, l10n.worldLabel(worldIdx)),
          );
        }(),
      GameMode.stealth => l10n.stealthHudBadge(level.index),
      GameMode.partyPass => () {
          final turn = l10n.partyTurnPlayer(_partyTurn);
          final baseIdx = _endlessBaseLevelIndex(level.index, seed: 3030);
          final endlessTitle = l10n.endlessTitle(
            level.index,
            l10n.worldLabel(baseIdx),
          );
          return '$turn • $endlessTitle';
        }(),
      GameMode.burstPuzzle => l10n.burstHudBadge(level.index),
      GameMode.bossRush => l10n.bossRushHudBadge(level.index),
      GameMode.gauntlet => l10n.gauntletHudBadge(
        _gauntlet?.round ?? level.index,
        _gauntlet?.maxRounds ?? 12,
      ),
      GameMode.splitDuel => l10n.duelFillLine(
          ((_hud.p1DuelFill.value) * 100).round(),
          ((_hud.p2DuelFill.value) * 100).round(),
        ),
      _ => l10n.campaignStageBadge(
          level.index,
          l10n.levelTitle(level.index),
        ),
    };
  }

  LevelConfig _applyAssist(LevelConfig base) {
    if (widget.tutorialMode) {
      return base.copyWith(
        patienceDrainPerSec: 0,
        bowlHalfWidth: base.bowlHalfWidth * 1.2,
        maxMessDrops: base.maxMessDrops * 4,
        secondaryTargetHalfWidth: base.secondaryTargetHalfWidth * 1.2,
      );
    }
    if (!_localProgress.assistMode) return base;
    return AssistProfile.relaxed.applyTo(base);
  }

  LevelConfig _buildLevel(int index) {
    if (widget.studioLevel != null) {
      return widget.studioLevel!.toLevelConfig(testPlay: !widget.studioVerify);
    }
    final raw = switch (widget.mode) {
      GameMode.campaignSingle ||
      GameMode.classicSurvival =>
        LevelCatalog.forCampaignIndex(index),
      GameMode.endless => LevelCatalog.endlessLevel(index),
      GameMode.stealth => LevelCatalog.stealthStage(index),
      GameMode.blitz => LevelCatalog.blitzTarget(index),
      GameMode.daily => LevelCatalog.dailyChallenge(DateTime.now()),
      GameMode.partyPass => LevelCatalog.endlessLevel(index + 5, seed: 3030),
      GameMode.burstPuzzle => LevelCatalog.burstPuzzleStage(index),
      GameMode.splitDuel => LevelCatalog.splitDuelStage(),
      GameMode.bossRush => LevelCatalog.bossRushStage(index),
      GameMode.gauntlet =>
        (_gauntlet ??= widget.gauntletWeekly
                ? GauntletRun.weekly()
                : GauntletRun.fresh())
            .levelForCurrentRound(),
      GameMode.sandbox => () {
          final template = LevelCatalog.forCampaignIndex(_sandboxWorldIndex);
          final worldLabel = LevelCatalog.worldLabelForLevel(template.index);
          final l10n = context.l10n;
          return LevelConfig(
            index: template.index,
            title: l10n.labCustomCourseTitle(worldLabel),
            subtitle: l10n.labCustomCourseSubtitle,
            scene: template.scene,
            targetKind: template.targetKind,
            outfit: template.outfit,
            stance: template.stance,
            toiletX: template.toiletX,
            bowlRimY: template.bowlRimY,
            bowlHalfWidth: template.bowlHalfWidth,
            deflectors: [...template.deflectors, ..._sandboxMirrors],
            bumpers: [...template.bumpers, ..._sandboxBumpers],
            coinRings: template.coinRings,
            portals: template.portals,
            airVents: template.airVents,
            gravityOrbs: template.gravityOrbs,
            bouncePads: [...template.bouncePads, ..._sandboxBouncePads],
            splitterPrisms: [...template.splitterPrisms, ..._sandboxSplitters],
            slowMoZones: [...template.slowMoZones, ..._sandboxSlowMo],
            windTunnels: [...template.windTunnels, ..._sandboxWindTunnels],
            rotatingPaddles: template.rotatingPaddles,
            gravityFlipStrips: template.gravityFlipStrips,
            pressureSwitches: template.pressureSwitches,
            physicsProps: [...template.physicsProps, ..._sandboxProps],
            physics: _sandboxParams,
            patienceDrainPerSec: 0.0,
            bladderCapacity: 50.0,
            maxMessDrops: 999999,
            targetBowlDrops: 999999,
          );
        }(),
    };
    return _applyAssist(raw);
  }

  LevelConfig _prepareLevel(LevelConfig level) {
    var next = level;
    if (widget.timeAttack ||
        widget.challengeInvite?.mode == 'timeAttack') {
      next = next.copyWith(patienceDrainPerSec: 0);
    }
    return next;
  }

  int _resolveRunSeed(LevelConfig level) {
    if (widget.forcedSeed != null) return widget.forcedSeed!;
    if (widget.challengeInvite != null) return widget.challengeInvite!.seed;
    if (widget.mode == GameMode.gauntlet && _gauntlet != null) {
      return _gauntlet!.seed + _gauntlet!.round * 17;
    }
    return level.index * 997 + 13;
  }

  PhysicsEngine _createEngine(LevelConfig level, {required int seed}) {
    return PhysicsEngine(
      level: level,
      stealthMode: widget.mode == GameMode.stealth,
      splitDuelMode: widget.mode == GameMode.splitDuel,
      burstMode: widget.mode == GameMode.burstPuzzle,
      activeModifiers: (widget.mode == GameMode.campaignSingle ||
              widget.mode == GameMode.endless)
          ? _localProgress.activeModifiers
          : const {},
      gauntletMods: _gauntlet?.mods ?? GauntletMods.none,
      randomSeed: seed,
    );
  }

  void _beginInputRecording() {
    _inputRecorder = InputRecorder(seed: _runSeed);
    _recFlow = _engine.isFlowing;
    _recLid = _engine.lidOpen;
    _inputRecorder!.aim(
      tSec: 0,
      angleDeg: _engine.aimAngleDeg,
      force: _engine.aimForce,
    );
    _inputRecorder!.flow(tSec: 0, on: _engine.isFlowing);
    _inputRecorder!.lid(tSec: 0, open: _engine.lidOpen);
  }

  void _setupRaceGhost() {
    _ghostEngine = null;
    _ghostDriver = null;
    if (!widget.raceGhost) return;
    if (!_quality.allows(Fx.raceGhost)) return;
    final encoded = _localProgress.ghostTapesByLevel[_currentLevel.index];
    final tape = GhostTape.tryDecode(encoded);
    if (tape == null || tape.events.isEmpty) return;
    final ghostLevel = _prepareLevel(
      LevelCatalog.forCampaignIndex(_currentLevel.index),
    );
    final ghost = _createEngine(ghostLevel, seed: tape.seed);
    ghost.burstCap = 0;
    ghost.rippleCap = 0;
    ghost.decalCap = 0;
    _ghostEngine = ghost;
    _ghostDriver = GhostDriver(
      tape: tape,
      applyAim: (a, f) => ghost.setAim(angleDeg: a, force: f),
      applyFlow: (on) => ghost.isFlowing = on,
      applyLid: (open) {
        if (ghost.lidOpen != open) ghost.toggleLid();
      },
      applySupply: (idx) {
        if (idx < 0 || idx >= SupplyKind.values.length) return;
        ghost.applySupplyBoost(SupplyKind.values[idx]);
      },
      step: ghost.step,
    );
  }

  void _sampleRecorder() {
    final rec = _inputRecorder;
    if (rec == null) return;
    final t = _engine.elapsedSec;
    rec.aim(
      tSec: t,
      angleDeg: _engine.aimAngleDeg,
      force: _engine.aimForce,
    );
    if (_recFlow != _engine.isFlowing) {
      _recFlow = _engine.isFlowing;
      rec.flow(tSec: t, on: _engine.isFlowing);
    }
    if (_recLid != _engine.lidOpen) {
      _recLid = _engine.lidOpen;
      rec.lid(tSec: t, open: _engine.lidOpen);
    }
  }

  String _challengeModeId() {
    if (widget.timeAttack) return 'timeAttack';
    return switch (widget.mode) {
      GameMode.daily => 'daily',
      GameMode.endless => 'endless',
      _ => 'stage',
    };
  }

  bool get _canChallengeFriend =>
      widget.mode == GameMode.daily ||
      widget.mode == GameMode.endless ||
      widget.mode == GameMode.campaignSingle ||
      widget.timeAttack ||
      widget.challengeInvite != null;

  void _onTick(Duration elapsed) {
    final prev = _lastTick;
    _lastTick = elapsed;
    if (prev == null) return;
    final dt = (elapsed - prev).inMicroseconds / 1000000.0;
    if (dt <= 0) return;

    final reduced = _localProgress.reducedMotion;
    final juiceOk = _quality.effective != GraphicsQuality.low;

    _hud.ambientTime += dt;
    if (_surgeBannerSec > 0) {
      _surgeBannerSec = math.max(0.0, _surgeBannerSec - dt);
    }
    if (_moodJoySec > 0) {
      _moodJoySec = math.max(0.0, _moodJoySec - dt);
    }
    if (_moodOopsSec > 0) {
      _moodOopsSec = math.max(0.0, _moodOopsSec - dt);
    }
    _feel.tick(dt, reducedMotion: reduced);
    _hud.cameraShake = _feel.shake;
    widget.musicService?.tick(dt);

    var needsTreeRebuild = false;

    if (_phase == GamePhase.playing) {
      if (_pendingWinFinish) {
        _winSlowMoRemaining -= dt;
        final slowDt = reduced ? dt : dt * 0.35;
        _engine.step(slowDt);
        if (_winSlowMoRemaining <= 0) {
          _pendingWinFinish = false;
          _finalizeWin();
          needsTreeRebuild = true;
        }
        _syncHudNotifiers();
        _hud.bumpFrame();
        if (needsTreeRebuild && mounted) setState(() {});
        return;
      }

      if (widget.mode == GameMode.blitz) {
        _blitzRemainingSec = math.max(0.0, _blitzRemainingSec - dt);
        if (_blitzRemainingSec <= 0.0 && !_engine.isWon) {
          _handleBlitzTimeUp();
          if (mounted) setState(() {});
          return;
        }
      }

      _applyKeyboardAim(dt);
      if (_localProgress.aimScheme == AimScheme.joystick &&
          _joystickDelta != Offset.zero) {
        final sens = _aimSens;
        final targetAngle =
            _engine.aimAngleDeg + (-_joystickDelta.dy) * 46.0 * dt * sens;
        final targetForce =
            _engine.aimForce + _joystickDelta.dx * 0.55 * dt * sens;
        _engine.setAim(
          angleDeg: _blendAim(_engine.aimAngleDeg, targetAngle),
          force: _blendAim(_engine.aimForce, targetForce),
        );
      }
      if (_gamepadStick != Offset.zero) {
        final sens = _aimSens;
        final targetAngle =
            _engine.aimAngleDeg + _gamepadStick.dy * 48.0 * dt * sens;
        final targetForce =
            _engine.aimForce + _gamepadStick.dx * 0.55 * dt * sens;
        _engine.setAim(
          angleDeg: _blendAim(_engine.aimAngleDeg, targetAngle),
          force: _blendAim(_engine.aimForce, targetForce),
        );
      }
      if (_gamepadPressureAxis != 0.0 && _localProgress.pressureFlowEnabled) {
        _engine.setAim(
          pressure: _engine.flowPressure + _gamepadPressureAxis * 0.9 * dt,
        );
      }
      final simDt = _feel.scaleDt(dt, reducedMotion: reduced);
      _engine.step(simDt);
      _sampleRecorder();
      _ghostDriver?.update(simDt);
      final streaming =
          _engine.isFlowing && _engine.bladder > 0.0 && !_engine.isWon;
      widget.soundService.updateStreamFlow(
        streaming,
        pressure: _engine.flowPressure,
        combo: _engine.comboStreak,
      );
      widget.musicService?.updateGameplayCues(
        combo: _engine.comboStreak,
        blitzRemainingSec:
            widget.mode == GameMode.blitz ? _blitzRemainingSec : null,
        streamActive: streaming,
      );
      _feel.observeCombo(_engine.comboStreak, reducedMotion: reduced);
      if (_feel.takeComboBreakTsk()) {
        widget.soundService.playComboBreakTsk();
      }

      if (widget.tutorialMode && _coach.isActive) {
        final aimDelta =
            (_engine.aimAngleDeg - _aimBaselineAngle).abs();
        final forceDelta =
            (_engine.aimForce - _aimBaselineForce).abs();
        if (aimDelta > 8 || forceDelta > 0.08) {
          _coach.onEvent(CoachMarkEvent.aimChanged);
        }
        if (_engine.isFlowing) {
          _coach.onEvent(CoachMarkEvent.flowStarted);
        }
      }

      for (final evt in _engine.pendingEvents) {
        widget.soundService.handleEngineEvent(
          evt,
          targetKind: _currentLevel.targetKind,
          comboStreak: _engine.comboStreak,
        );
        if (widget.tutorialMode) {
          if (evt == EngineEvent.bullseyeHit) {
            _coach.onEvent(CoachMarkEvent.bullseyeHit);
          }
          if (evt == EngineEvent.levelWon) {
            _coach.onEvent(CoachMarkEvent.levelWon);
          }
        }
        if (evt == EngineEvent.bullseyeHit) {
          _moodJoySec = 0.55;
          _feel.triggerHitStop(
            bullseye: true,
            reducedMotion: reduced,
            qualityAllows: true,
          );
          _feel.triggerPunch(
            reducedMotion: reduced,
            qualityAllows: juiceOk,
          );
          _feel.triggerShake(2.4, reducedMotion: reduced);
        } else if (evt == EngineEvent.lidFlipped) {
          _feel.triggerHitStop(
            bullseye: false,
            reducedMotion: reduced,
            qualityAllows: true,
          );
          _feel.triggerShake(2.0, reducedMotion: reduced);
        } else if (evt == EngineEvent.splashIn) {
          _feel.triggerShake(1.1, reducedMotion: reduced);
        } else if (evt == EngineEvent.floorSplat) {
          _moodOopsSec = 0.7;
        } else if (evt == EngineEvent.physicsShifted) {
          _surgeBannerSec = 1.6;
          _feel.triggerShake(4.0, reducedMotion: reduced);
        } else if (evt == EngineEvent.rimClink || evt == EngineEvent.bumperHit) {
          _feel.triggerShake(1.8, reducedMotion: reduced);
        } else if (evt == EngineEvent.attemptFailed ||
            evt == EngineEvent.sleeperWoke) {
          _feel.triggerFailJuice(reducedMotion: reduced);
        } else if (evt == EngineEvent.levelWon) {
          _feel.triggerWinJuice(reducedMotion: reduced);
          widget.musicService?.playStinger(win: true);
        }
      }
      _engine.pendingEvents.clear();
      _hud.cameraShake = _feel.shake;

      if (_engine.isWon && _phase == GamePhase.playing) {
        if (widget.mode == GameMode.blitz) {
          _advanceBlitzRound();
          _quality.beginRoundSample();
          _applyQualityCaps();
          needsTreeRebuild = true;
        } else if (reduced) {
          _feel.triggerWinJuice(reducedMotion: true);
          widget.musicService?.playStinger(win: true);
          _finalizeWin();
          needsTreeRebuild = true;
        } else {
          _pendingWinFinish = true;
          _winSlowMoRemaining = 0.42;
          _feel.triggerWinJuice(reducedMotion: false);
          widget.musicService?.playStinger(win: true);
        }
      } else if (_engine.failReason != FailReason.none &&
          _phase == GamePhase.playing) {
        _feel.triggerFailJuice(reducedMotion: reduced);
        widget.musicService?.playStinger(win: false);
        _handleAttemptFail();
        needsTreeRebuild = true;
      }
    }

    _syncHudNotifiers();
    _hud.bumpFrame();
    if (needsTreeRebuild && mounted) {
      setState(() {});
    }
  }

  CharacterMood get _characterMood => deriveCharacterMood(
        isWon: _engine.isWon || _phase == GamePhase.won,
        isFlowing: _engine.isFlowing,
        tankRatio: _engine.bladder.clamp(0.0, 1.0),
        patienceRatio: _engine.patience.clamp(0.0, 1.0),
        recentSpill: _moodOopsSec > 0,
        recentBullseye: _moodJoySec > 0,
      );

  String? _comboAnnouncerLabel(AppLocalizations l10n) {
    return switch (_feel.announcerKey) {
      'comboOnFire' => l10n.comboOnFire,
      'comboHeatingUp' => l10n.comboHeatingUp,
      'comboBlazing' => l10n.comboBlazing,
      'comboLegendary' => l10n.comboLegendary,
      _ => null,
    };
  }

  void _syncLevelAudio() {
    widget.soundService.setRoomAcoustics(_currentLevel.scene);
    widget.musicService?.playForLevel(
      levelIndex: _currentLevel.index,
      scene: _currentLevel.scene,
      isBoss: _currentLevel.isSensorBoss ||
          _currentLevel.isCarouselBoss ||
          widget.mode == GameMode.bossRush,
    );
  }

  Widget _wrapFailDesaturate(Widget child) {
    final amount = _feel.failDesaturate;
    if (amount <= 0.02) return child;
    final sat = (1.0 - amount * 0.85).clamp(0.0, 1.0);
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(_desaturateMatrix(sat)),
      child: child,
    );
  }

  static List<double> _desaturateMatrix(double sat) {
    final inv = 1.0 - sat;
    return <double>[
      0.2126 * inv + sat,
      0.7152 * inv,
      0.0722 * inv,
      0,
      0,
      0.2126 * inv,
      0.7152 * inv + sat,
      0.0722 * inv,
      0,
      0,
      0.2126 * inv,
      0.7152 * inv,
      0.0722 * inv + sat,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  void _advanceBlitzRound() {
    _blitzCleared++;
    _blitzCoinsEarned += 6 + _engine.collectedBonusCoins;
    _blitzRemainingSec = (_blitzRemainingSec + 4.0).clamp(0.0, 99.0);
    widget.soundService.handleEngineEvent(EngineEvent.coinPickup);
    _currentLevel = LevelCatalog.blitzTarget(_blitzCleared + 1);
    _engine.resetForLevel(_currentLevel);
    setState(() {});
  }

  void _handleBlitzTimeUp() {
    widget.soundService.handleEngineEvent(EngineEvent.levelWon);
    final totalCoins = _blitzCoinsEarned + (_blitzCleared * 2);
    final newAchievements = <AchievementId>[];
    var earnedSet = {..._localProgress.earnedAchievements};
    var achCoins = 0;
    if (_blitzCleared >= 4 && !earnedSet.contains(AchievementId.blitzRunner)) {
      earnedSet.add(AchievementId.blitzRunner);
      newAchievements.add(AchievementId.blitzRunner);
      achCoins += AchievementId.blitzRunner.rewardCoins;
    }

    final bestCleared = math.max(_localProgress.blitzBestCount, _blitzCleared);
    var updated = _localProgress.copyWith(
      coins: _localProgress.coins + totalCoins + achCoins,
      blitzBestCount: bestCleared,
      earnedAchievements: earnedSet,
      totalFlushes: _localProgress.totalFlushes + _blitzCleared,
    );

    final blitzResult = LevelResult(
      levelIndex: _blitzCleared,
      stars: _blitzCleared >= 5 ? 3 : (_blitzCleared >= 3 ? 2 : 1),
      accuracy: _engine.accuracy,
      messPercent: _engine.messRatio,
      elapsedSec: 60.0,
      score: _blitzCleared * 450,
      maxCombo: _engine.maxCombo,
      bullseyeRatio: _engine.bullseyeRatio,
      coinsEarned: totalCoins + achCoins,
      blitzCleared: _blitzCleared,
      bullseyeHits: _engine.bullseyeHits,
      coinRingsCollected: _engine.collectedCoinRings.length,
      newlyUnlockedAchievements: newAchievements,
    );
    if (_blitzCleared > 0) {
      final meta = MetaProgress.applyClear(
        progress: updated,
        result: blitzResult,
        mode: GameMode.blitz,
        level: _currentLevel,
        usedSupplies: _suppliesUsedThisRound,
      );
      updated = meta.progress;
      _xpBefore = meta.xpBefore;
      _xpGained = meta.xpGained;
    }
    _localProgress = updated;
    widget.onProgressChanged(updated);

    _lastResult = blitzResult;
    _phase = _blitzCleared > 0 ? GamePhase.won : GamePhase.gameOver;
    if (_phase == GamePhase.gameOver) {
      _engine.failReason = FailReason.blitzTimeUp;
    }
  }

  double get _aimSens => _localProgress.aimSensitivity.clamp(0.5, 2.0);

  double _blendAim(double current, double target) {
    final s = _localProgress.aimSmoothing.clamp(0.0, 1.0);
    final t = (1.0 - s * 0.85).clamp(0.12, 1.0);
    return current + (target - current) * t;
  }

  void _applyKeyboardAim(double dt) {
    final sens = _aimSens;
    var angle = _engine.aimAngleDeg;
    var force = _engine.aimForce;
    if (_heldKeys.contains(LogicalKeyboardKey.arrowUp) ||
        _heldKeys.contains(LogicalKeyboardKey.keyW)) {
      angle += 46.0 * dt * sens;
    }
    if (_heldKeys.contains(LogicalKeyboardKey.arrowDown) ||
        _heldKeys.contains(LogicalKeyboardKey.keyS)) {
      angle -= 46.0 * dt * sens;
    }
    if (_heldKeys.contains(LogicalKeyboardKey.arrowRight) ||
        _heldKeys.contains(LogicalKeyboardKey.keyD)) {
      force += 0.55 * dt * sens;
    }
    if (_heldKeys.contains(LogicalKeyboardKey.arrowLeft) ||
        _heldKeys.contains(LogicalKeyboardKey.keyA)) {
      force -= 0.55 * dt * sens;
    }
    _engine.setAim(
      angleDeg: _blendAim(_engine.aimAngleDeg, angle),
      force: _blendAim(_engine.aimForce, force),
    );
  }

  void _finalizeWin() {
    var res = _engine.buildWinResult();
    if (_localProgress.assistMode) {
      res = res.copyWith(
        stars: AssistProfile.relaxed.capStars(res.stars),
        assistUsed: true,
      );
    }
    _failsOnCurrentStage = 0;
    _showHintChip = false;
    _clearHintArc();

    // 2-Player Party pass-and-play turn 1 -> hand over to Player 2
    if (widget.mode == GameMode.partyPass && _partyTurn == 1) {
      _partyP1Result = res;
      final l10n = context.l10n;
      _partyWaitingMsg = l10n.partyP1Scored(
        (res.accuracy * 100).round(),
        res.elapsedSec.toStringAsFixed(1),
      );
      _phase = GamePhase.won;
      setState(() {});
      return;
    }

    var coinsEarned = res.coinsEarned;
    String? partySummary;
    if (widget.mode == GameMode.partyPass && _partyP1Result != null) {
      final l10n = context.l10n;
      final p1 = _partyP1Result!;
      final p1Acc = (p1.accuracy * 100).round();
      final p2Acc = (res.accuracy * 100).round();
      if (p2Acc > p1Acc || (p2Acc == p1Acc && res.elapsedSec < p1.elapsedSec)) {
        partySummary = l10n.partyP2Wins('$p2Acc', '$p1Acc');
      } else {
        partySummary = l10n.partyP1Wins('$p1Acc', '$p2Acc');
      }
      coinsEarned += 15;
    }

    var updated = _localProgress.copyWith(
      totalFlushes: _localProgress.totalFlushes + 1,
    );

    if (updated.rememberLastAim) {
      updated = updated.copyWith(
        lastAimByLevel: {
          ...updated.lastAimByLevel,
          _currentLevel.index: [_engine.aimAngleDeg, _engine.aimForce],
        },
      );
    }

    if (_engine.bestShotArc.isNotEmpty) {
      updated = updated.copyWith(
        bestArcByLevel: {
          ...updated.bestArcByLevel,
          _currentLevel.index: _engine.bestShotArc,
        },
      );
    }

    _isNewBestStars = false;
    _isNewBestAccuracy = false;
    _unlockedChapterIndex = null;

    if (widget.mode == GameMode.campaignSingle ||
        widget.mode == GameMode.classicSurvival) {
      final prevStars = updated.starsByLevel[res.levelIndex] ?? 0;
      final isFirstClear = prevStars == 0;
      if (isFirstClear) {
        coinsEarned += 20 + (res.stars - 1) * 5;
      } else {
        final newStars = math.max(0, res.stars - prevStars);
        coinsEarned += 8 + newStars * 5;
      }

      final prevAcc = updated.bestAccuracyByLevel[res.levelIndex] ?? 0.0;
      _isNewBestStars = res.stars > prevStars;
      _isNewBestAccuracy = res.accuracy > prevAcc;
      final prevHighest = updated.highestUnlockedLevel;
      final maxStage = LevelCatalog.allCampaignAndPuzzles.length;
      final nextUnlocked = math.max(
        prevHighest,
        (res.levelIndex + 1).clamp(1, maxStage),
      );
      final prevChapter = LevelCatalog.chapterIndexForLevel(prevHighest);
      final nextChapter = LevelCatalog.chapterIndexForLevel(nextUnlocked);
      if (nextChapter > prevChapter) {
        _unlockedChapterIndex = nextChapter;
      }
      updated = updated.copyWith(
        highestUnlockedLevel: nextUnlocked,
        starsByLevel: {
          ...updated.starsByLevel,
          res.levelIndex: math.max(prevStars, res.stars),
        },
        bestAccuracyByLevel: {
          ...updated.bestAccuracyByLevel,
          res.levelIndex: math.max(prevAcc, res.accuracy),
        },
      );
    } else if (widget.mode == GameMode.endless) {
      _endlessStreak++;
      _endlessScore += res.score;
      coinsEarned += 12 + (_endlessStreak * 2).clamp(0, 12);
      updated = updated.copyWith(
        endlessBestScore: math.max(updated.endlessBestScore, _endlessScore),
        endlessBestStreak: math.max(updated.endlessBestStreak, _endlessStreak),
      );
    } else if (widget.mode == GameMode.stealth) {
      coinsEarned += 20 + (res.stealthNoise < 0.35 ? 10 : 0);
    } else if (widget.mode == GameMode.burstPuzzle ||
        widget.mode == GameMode.bossRush ||
        widget.mode == GameMode.splitDuel) {
      coinsEarned += 22;
      if (widget.mode == GameMode.bossRush) {
        updated = updated.copyWith(
          bossRushBest: math.max(updated.bossRushBest, _currentLevel.index),
        );
      }
    } else if (widget.mode == GameMode.gauntlet) {
      final g = _gauntlet!;
      g.onRoundWon(roundScore: res.score);
      coinsEarned = 0;
      _lives = g.lives;
      _hud.setLives(_lives);
    } else if (widget.mode == GameMode.daily) {
      final now = DateTime.now();
      final today = '${now.year}-${now.month}-${now.day}';
      final firstDaily = updated.dailyCompletedDate != today;
      coinsEarned += firstDaily ? 45 : 15;

      // Chill 7-day Daily Streak tracking + Day 3 / Day 7 free Supply bonus
      var nextStreak = updated.dailyStreakCount;
      var nextSupplies = {...updated.supplies};
      if (updated.lastDailyStreakDate != today) {
        nextStreak = ((nextStreak) % 7) + 1;
        if (nextStreak == 3 || nextStreak == 7) {
          final kind = nextStreak == 3
              ? SupplyKind.extraTime
              : SupplyKind.extraChance;
          nextSupplies[kind] =
              ((nextSupplies[kind] ?? 0) + 1).clamp(0, kind.maxStock);
        }
      }
      updated = updated
          .copyWith(
            dailyCompletedDate: today,
            dailyStreakCount: nextStreak,
            lastDailyStreakDate: today,
            supplies: nextSupplies,
          )
          .withDailyHistoryDate(today);
    }

    // +30% Heat challenge modifier bonus + lifetime Target Mastery hits!
    if ((widget.mode == GameMode.campaignSingle ||
            widget.mode == GameMode.endless) &&
        _localProgress.activeModifiers.isNotEmpty) {
      coinsEarned = (coinsEarned * 1.30).round();
    }

    final targetKey = _currentLevel.targetKind.name;
    final nextHitsByTarget = {
      ...updated.hitsByTarget,
      targetKey: (updated.hitsByTarget[targetKey] ?? 0) + _engine.bowlHits,
    };
    updated = updated.copyWith(hitsByTarget: nextHitsByTarget);

    // Evaluate Sticker Achievements cleanly!
    final earnedSet = {...updated.earnedAchievements};
    final newlyUnlocked = <AchievementId>[];
    void award(AchievementId id, bool cond) {
      if (cond && !earnedSet.contains(id)) {
        earnedSet.add(id);
        newlyUnlocked.add(id);
        coinsEarned += id.rewardCoins;
      }
    }

    award(AchievementId.sniper, res.accuracy >= 0.99 && res.messHits == 0);
    award(AchievementId.billiardPro, res.wasBankWin || res.bankedHits >= 10);
    award(
      AchievementId.gentleman,
      _currentLevel.startsWithLidClosed && res.closedLidHits == 0,
    );
    award(AchievementId.comboMaster, res.maxCombo >= 25);
    award(
      AchievementId.stealthGhost,
      widget.mode == GameMode.stealth && res.stealthNoise < 0.40,
    );
    award(AchievementId.dailyVictor, widget.mode == GameMode.daily);
    award(
      AchievementId.campaignChampion,
      res.levelIndex >= LevelCatalog.allCampaignAndPuzzles.length ||
          updated.totalStars >= LevelCatalog.maxStars,
    );

    updated = updated.copyWith(
      coins: updated.coins + coinsEarned,
      earnedAchievements: earnedSet,
    );

    res = res.copyWith(
      coinsEarned: coinsEarned,
      newlyUnlockedAchievements: newlyUnlocked,
      partySummary: partySummary,
    );

    final meta = MetaProgress.applyClear(
      progress: updated,
      result: res,
      mode: widget.mode,
      level: _currentLevel,
      usedSupplies: _suppliesUsedThisRound,
    );
    updated = meta.progress;
    _xpBefore = meta.xpBefore;
    _xpGained = meta.xpGained;

    // Level Studio Verify — require a clear, store winning input log.
    if (widget.studioVerify && widget.studioLevel != null) {
      final tape = _inputRecorder?.finish(
        levelIndex: 9001,
        elapsedSec: res.elapsedSec,
        won: true,
        accuracy: res.accuracy,
        score: res.score,
      );
      widget.onStudioVerified?.call(
        widget.studioLevel!.copyWith(
          verified: true,
          verifyTape: tape?.encode(),
          updatedAtMs: DateTime.now().millisecondsSinceEpoch,
          authorName: _localProgress.displayName,
        ),
      );
    }

    // Persist best input tape for ghost racing (campaign / TA).
    final recorder = _inputRecorder;
    if (recorder != null &&
        (widget.mode == GameMode.campaignSingle || widget.timeAttack)) {
      final tape = recorder.finish(
        levelIndex: _currentLevel.index,
        elapsedSec: res.elapsedSec,
        won: true,
        accuracy: res.accuracy,
        score: res.score,
      );
      final prevTape =
          GhostTape.tryDecode(updated.ghostTapesByLevel[_currentLevel.index]);
      final better = prevTape == null ||
          tape.elapsedSec < prevTape.elapsedSec - 1e-6 ||
          ((tape.elapsedSec - prevTape.elapsedSec).abs() < 1e-6 &&
              tape.accuracy > prevTape.accuracy);
      if (better) {
        updated = updated.copyWith(
          ghostTapesByLevel: GhostTape.storeEncoded(
            updated.ghostTapesByLevel,
            tape,
          ),
        );
      }
    }

    if (widget.timeAttack || widget.challengeInvite?.mode == 'timeAttack') {
      final medal = TimeAttackPar.medalFor(res.elapsedSec);
      _timeAttackMedalEarned = medal;
      final prevBest = updated.bestTimeByLevel[_currentLevel.index];
      final prevMedal =
          updated.timeAttackMedalByLevel[_currentLevel.index] ?? 0;
      updated = updated.copyWith(
        bestTimeByLevel: {
          ...updated.bestTimeByLevel,
          if (prevBest == null || res.elapsedSec < prevBest)
            _currentLevel.index: res.elapsedSec,
        },
        timeAttackMedalByLevel: {
          ...updated.timeAttackMedalByLevel,
          _currentLevel.index: math.max(prevMedal, medal),
        },
      );
    }

    final invite = widget.challengeInvite;
    if (invite != null) {
      final iWon = res.score > invite.score ||
          (res.score == invite.score && res.elapsedSec < invite.timeSec);
      final entry = ChallengeHistoryEntry(
        invite: invite,
        myScore: res.score,
        myTimeSec: res.elapsedSec,
        myAccuracy: res.accuracy,
        playedAtMs: DateTime.now().millisecondsSinceEpoch,
        iWon: iWon,
      );
      final hist = [
        for (final m in updated.challengeHistoryJson)
          ChallengeHistoryEntry.fromJson(m),
      ].whereType<ChallengeHistoryEntry>().toList();
      updated = updated.copyWith(
        challengeHistoryJson: [
          for (final e in ChallengeHistoryEntry.push(hist, entry)) e.toJson(),
        ],
      );
      final vs = iWon
          ? 'You beat ${invite.displayName}!'
          : '${invite.displayName} still leads.';
      res = res.copyWith(
        partySummary: res.partySummary == null
            ? 'You vs ${invite.displayName}: $vs'
            : '${res.partySummary}\nYou vs ${invite.displayName}: $vs',
      );
    }

    _lastResult = res;
    _phase = GamePhase.won;
    _localProgress = updated;
    widget.onProgressChanged(updated);
    _publishLiveWin(updated, res, newlyUnlocked);
    if (widget.mode == GameMode.gauntlet) {
      _onGauntletWinFinished();
      return;
    }
    if (newlyUnlocked.isNotEmpty && !widget.soundService.testMode && mounted) {
      final toastL10n = context.l10n;
      final names =
          newlyUnlocked.map((a) => toastL10n.achievementTitle(a)).join(', ');
      toastification.show(
        context: context,
        type: ToastificationType.info,
        style: ToastificationStyle.minimal,
        title: Text(
          newlyUnlocked.length == 1
              ? toastL10n.stickerUnlockedNamed(names)
              : toastL10n.stickersUnlockedCount(newlyUnlocked.length),
        ),
        description: newlyUnlocked.length == 1
            ? Text(toastL10n.achievementDesc(newlyUnlocked.first))
            : Text(names),
        autoCloseDuration: const Duration(seconds: 2),
      );
    }
    if (meta.newMedalIds.isNotEmpty &&
        !widget.soundService.testMode &&
        mounted) {
      SplashToast.show(context, title: context.l10n.metaMedalToast);
    }
    if (meta.levelsGained.isNotEmpty && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showLevelUpCelebration(
          context,
          levels: meta.levelsGained,
          reducedMotion: _localProgress.reducedMotion,
        );
      });
    }
    widget.onLevelWon?.call(res);
    if (widget.tutorialMode) {
      _coach.onEvent(CoachMarkEvent.levelWon);
      // Skip result ceremony — onboarding continues immediately.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onTutorialFinished?.call();
      });
    }
  }

  void _clearHintArc() {
    _hintTimer?.cancel();
    _hintTimer = null;
    _hintArc = null;
  }

  void _refreshHintChipVisibility() {
    final decision = decideHintArc(
      level: _currentLevel,
      savedBestArc: _localProgress.bestArcByLevel[_currentLevel.index],
    );
    _showHintChip = _failsOnCurrentStage >= 2 && decision != null;
  }

  Future<void> _activateHint({required bool useAd}) async {
    final decision = decideHintArc(
      level: _currentLevel,
      savedBestArc: _localProgress.bestArcByLevel[_currentLevel.index],
    );
    if (decision == null) return;

    if (useAd) {
      final ok = await widget.adService?.showRewardedAd(
            progress: _localProgress,
          ) ??
          false;
      if (!ok || !mounted) {
        if (mounted) {
          SplashToast.show(context, title: AdService.noAdMessage);
        }
        return;
      }
    } else {
      if (_localProgress.coins < EconomyConfig.hintCoinCost) return;
      final updated = _localProgress.copyWith(
        coins: _localProgress.coins - EconomyConfig.hintCoinCost,
      );
      _localProgress = updated;
      widget.onProgressChanged(updated);
    }

    List<Offset> arc;
    if (decision.source == HintArcSource.savedBest) {
      arc = [
        for (final pt in decision.savedArc!)
          if (pt.length >= 2) Offset(pt[0], pt[1]),
      ];
    } else {
      final target = Offset(
        _engine.currentToiletX,
        _engine.currentBowlRimY - 8,
      );
      _engine.solveAimForWorldPoint(target);
      arc = _engine.computeSightStub(steps: 22, totalTime: 6.0);
    }
    _clearHintArc();
    setState(() => _hintArc = arc);
    _hintTimer = Timer(const Duration(seconds: 6), () {
      if (mounted) setState(_clearHintArc);
    });
  }

  void _maybeSuggestAssist() {
    if (_assistPromptShown ||
        _localProgress.assistMode ||
        _failsOnCurrentStage < 4 ||
        widget.mode == GameMode.sandbox) {
      return;
    }
    _assistPromptShown = true;
    final l10n = context.l10n;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final enable = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.assistSuggestTitle),
          content: Text(l10n.assistSuggestBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.assistKeepTrying),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.assistEnable),
            ),
          ],
        ),
      );
      if (enable == true && mounted) {
        final updated = _localProgress.copyWith(assistMode: true);
        _localProgress = updated;
        widget.onProgressChanged(updated);
        final ang = _engine.aimAngleDeg;
        final force = _engine.aimForce;
        _currentLevel = _buildLevel(_currentLevel.index);
        _engine.resetForLevel(
          _currentLevel,
          initialAngleDeg: ang,
          initialForce: force,
        );
        setState(() {});
      }
    });
  }

  void _handleAttemptFail() {
    if (widget.mode == GameMode.sandbox && !widget.studioVerify) return;
    if (widget.tutorialMode) {
      _engine.resetForLevel(_currentLevel);
      _aimBaselineAngle = _engine.aimAngleDeg;
      _aimBaselineForce = _engine.aimForce;
      return;
    }
    _failsOnCurrentStage++;
    _refreshHintChipVisibility();
    _maybeSuggestAssist();
    if (widget.mode == GameMode.partyPass && _partyTurn == 1) {
      _partyP1Result = LevelResult(
        levelIndex: _currentLevel.index,
        stars: 0,
        accuracy: _engine.accuracy * 0.5,
        messPercent: _engine.messRatio,
        elapsedSec: _engine.elapsedSec,
        score: 0,
        maxCombo: _engine.maxCombo,
        bullseyeRatio: _engine.bullseyeRatio,
      );
      _partyWaitingMsg = context.l10n.partyP1Short;
      _phase = GamePhase.won;
      setState(() {});
      return;
    }
    if (widget.mode == GameMode.gauntlet && _gauntlet != null) {
      _gauntlet!.onRoundFailed();
      _lives = _gauntlet!.lives;
      _hud.setLives(_lives);
      if (_gauntlet!.phase == GauntletPhase.summary) {
        _persistGauntletSummary();
        _phase = GamePhase.gameOver;
      } else {
        _phase = GamePhase.lostAttempt;
      }
    } else {
      _lives--;
      _hud.setLives(_lives);
      if (_lives <= 0) {
        _phase = GamePhase.gameOver;
      } else {
        _phase = GamePhase.lostAttempt;
      }
    }
  }

  void _useSupply(SupplyKind kind) {
    if (_phase != GamePhase.playing) return;
    final stock = _localProgress.stockOf(kind);
    if (stock <= 0) return;

    if (_engine.applySupplyBoost(kind)) {
      widget.soundService.playUiTap();
      _inputRecorder?.supply(
        tSec: _engine.elapsedSec,
        kindIndex: SupplyKind.values.indexOf(kind),
      );
      final updated = _localProgress.copyWith(
        supplies: {
          ..._localProgress.supplies,
          kind: stock - 1,
        },
      );
      _localProgress = updated;
      _suppliesUsedThisRound = true;
      _pouchOpen = false;
      _flyingSupply = kind;
      widget.onProgressChanged(updated);
      setState(() {});
    }
  }

  void _refreshGadgetTip() {
    if (widget.tutorialMode) {
      _activeGadgetTip = null;
      return;
    }
    final unseen = unseenGadgetTipsFor(
      _currentLevel,
      _localProgress.seenGadgetTips,
    );
    _activeGadgetTip = unseen.isEmpty ? null : unseen.first;
    if (_activeGadgetTip != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _activeGadgetTip == null || widget.tutorialMode) {
          return;
        }
        _presentGadgetCoach(_activeGadgetTip!);
      });
    }
  }

  void _presentGadgetCoach(String tipId) {
    if (!mounted || widget.tutorialMode) return;
    final l10n = context.l10n;
    _coach.start([
      CoachMarkStep(
        id: tipId,
        title: l10n.gadgetTipTitle(tipId),
        body: l10n.gadgetTipBody(tipId),
        advanceOn: CoachMarkEvent.dismissed,
      ),
    ]);
  }

  void _dismissGadgetTip() {
    final tip = _activeGadgetTip;
    if (tip == null) return;
    final updated = _localProgress.copyWith(
      seenGadgetTips: {..._localProgress.seenGadgetTips, tip},
    );
    _localProgress = updated;
    widget.onProgressChanged(updated);
    _coach.onEvent(CoachMarkEvent.dismissed);
    _refreshGadgetTip();
    setState(() {});
  }

  void _useExtraChanceContinue() {
    final stock = _localProgress.stockOf(SupplyKind.extraChance);
    PlayerProgress updated;
    if (stock > 0) {
      updated = _localProgress.copyWith(
        supplies: {
          ..._localProgress.supplies,
          SupplyKind.extraChance: stock - 1,
        },
      );
    } else if (_localProgress.coins >= SupplyKind.extraChance.cost) {
      updated = _localProgress.copyWith(
        coins: _localProgress.coins - SupplyKind.extraChance.cost,
      );
    } else {
      return;
    }

    widget.soundService.playUiTap();
    _suppliesUsedThisRound = true;
    _localProgress = updated;
    widget.onProgressChanged(updated);
    _lives = 1;
    _engine.resetForLevel(_currentLevel);
    _lastResult = null;
    _phase = GamePhase.playing;
    setState(() {});
  }

  void _retryAttempt() {
    widget.soundService.playUiTap();
    _pendingWinFinish = false;
    _partyWaitingMsg = null;
    _suppliesUsedThisRound = false;
    _xpBefore = 0;
    _xpGained = 0;
    if (_phase == GamePhase.gameOver || widget.mode == GameMode.partyPass) {
      _partyTurn = 1;
      _partyP1Result = null;
      if (widget.mode == GameMode.gauntlet) {
        _startFreshGauntlet();
      } else {
        _lives = widget.mode == GameMode.bossRush ? 5 : _maxLives;
        if (widget.mode == GameMode.classicSurvival) {
          _currentLevel = LevelCatalog.forCampaignIndex(1);
        } else if (widget.mode == GameMode.endless) {
          _endlessStreak = 0;
          _endlessScore = 0;
          _currentLevel = LevelCatalog.endlessLevel(1);
        } else if (widget.mode == GameMode.blitz) {
          _blitzRemainingSec = 60.0;
          _blitzCleared = 0;
          _blitzCoinsEarned = 0;
          _currentLevel = LevelCatalog.blitzTarget(1);
        }
      }
    } else if (widget.mode == GameMode.gauntlet) {
      // Keep run lives; rebuild level with current perks.
      _currentLevel = _gauntlet!.levelForCurrentRound();
      _lives = _gauntlet!.lives;
      _hud.setLives(_lives);
    }
    if (widget.mode == GameMode.gauntlet) {
      _rebuildGauntletEngine();
    } else {
      _engine.resetForLevel(_currentLevel);
    }
    _restoreLastAimIfSaved(_currentLevel.index);
    _beginInputRecording();
    _setupRaceGhost();
    _syncLevelAudio();
    _lastResult = null;
    _surgeBannerSec = 0.0;
    _timeAttackMedalEarned = 0;
    _refreshGadgetTip();
    _phase = GamePhase.playing;
    setState(() {});
  }

  void _startPartyTurn2() {
    widget.soundService.playUiTap();
    _partyTurn = 2;
    _partyWaitingMsg = null;
    _lives = _maxLives;
    _engine.resetForLevel(_currentLevel);
    _lastResult = null;
    _phase = GamePhase.playing;
    setState(() {});
  }

  void _startFreshGauntlet() {
    _gauntlet = widget.gauntletWeekly
        ? GauntletRun.weekly()
        : GauntletRun.fresh();
    _gauntletNewBest = false;
    _lives = _gauntlet!.startingLives;
    _hud.setLives(_lives);
    _currentLevel = _gauntlet!.levelForCurrentRound();
    _rebuildGauntletEngine();
  }

  void _rebuildGauntletEngine() {
    final g = _gauntlet!;
    _engine = PhysicsEngine(
      level: g.levelForCurrentRound(),
      gauntletMods: g.mods,
      randomSeed: g.seed + g.round * 17,
    );
    _currentLevel = _engine.level;
    _applyQualityCaps();
    _quality.beginRoundSample();
  }

  void _persistGauntletSummary() {
    final g = _gauntlet!;
    var updated = _localProgress;
    final depth = g.clearedRounds;
    if (g.weekly) {
      final week = g.weekKey ?? GauntletRun.isoWeekKey(DateTime.now().toUtc());
      final same = updated.weeklyGauntletWeekKey == week;
      final prev = same ? updated.weeklyGauntletBestDepth : 0;
      _gauntletNewBest = depth > prev;
      updated = updated.copyWith(
        coins: updated.coins + g.coinsEarned,
        weeklyGauntletBestDepth: math.max(prev, depth),
        weeklyGauntletWeekKey: week,
      );
    } else {
      _gauntletNewBest = depth > updated.gauntletBestDepth;
      updated = updated.copyWith(
        coins: updated.coins + g.coinsEarned,
        gauntletBestDepth: math.max(updated.gauntletBestDepth, depth),
      );
    }
    _localProgress = updated;
    widget.onProgressChanged(updated);
  }

  void _onGauntletWinFinished() {
    final g = _gauntlet!;
    if (g.phase == GauntletPhase.summary) {
      _persistGauntletSummary();
    }
    setState(() {});
  }

  void _advanceGauntletAfterPerk() {
    final g = _gauntlet!;
    _currentLevel = g.levelForCurrentRound();
    _lives = g.lives;
    _hud.setLives(_lives);
    _rebuildGauntletEngine();
    _restoreLastAimIfSaved(_currentLevel.index);
    _syncLevelAudio();
    _lastResult = null;
    _surgeBannerSec = 0.0;
    _failsOnCurrentStage = 0;
    _phase = GamePhase.playing;
    g.phase = GauntletPhase.playing;
    setState(() {});
  }

  Future<void> _maybeInterstitialAfterWin() async {
    final ads = widget.adService;
    if (ads == null) return;
    final result = await ads.maybeShowInterstitialAfterWin(_localProgress);
    if (!result.shown || !mounted) return;
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    final count = _localProgress.interstitialDayKey == today
        ? _localProgress.interstitialAdsToday
        : 0;
    final updated = _localProgress.copyWith(
      lastInterstitialAtMs: now.millisecondsSinceEpoch,
      interstitialAdsToday: count + 1,
      interstitialDayKey: today,
    );
    _localProgress = updated;
    widget.onProgressChanged(updated);
  }

  void _advanceNextLevel() {
    widget.soundService.playUiTap();
    unawaited(_maybeInterstitialAfterWin());
    _pendingWinFinish = false;
    _suppliesUsedThisRound = false;
    _xpBefore = 0;
    _xpGained = 0;
    if (widget.mode == GameMode.gauntlet) {
      _advanceGauntletAfterPerk();
      return;
    }
    final nextIdx = _currentLevel.index + 1;
    if (widget.mode == GameMode.endless) {
      _currentLevel = LevelCatalog.endlessLevel(nextIdx);
    } else if (widget.mode == GameMode.stealth) {
      _currentLevel = LevelCatalog.stealthStage(nextIdx);
    } else if (widget.mode == GameMode.burstPuzzle) {
      _currentLevel = LevelCatalog.burstPuzzleStage(nextIdx);
    } else if (widget.mode == GameMode.bossRush) {
      _currentLevel = LevelCatalog.bossRushStage(nextIdx);
    } else if (widget.mode == GameMode.partyPass) {
      _partyTurn = 1;
      _partyP1Result = null;
      _currentLevel = LevelCatalog.endlessLevel(nextIdx, seed: 3030);
    } else {
      _currentLevel = LevelCatalog.forCampaignIndex(nextIdx);
    }
    _engine.resetForLevel(_currentLevel);
    _restoreLastAimIfSaved(_currentLevel.index);
    _syncLevelAudio();
    _lastResult = null;
    _surgeBannerSec = 0.0;
    _failsOnCurrentStage = 0;
    _assistPromptShown = false;
    _showHintChip = false;
    _clearHintArc();
    _refreshGadgetTip();
    _phase = GamePhase.playing;
    setState(() {});
  }

  bool _draggingP2Aim = false;

  bool _hitLiftableLid(Offset worldPos) {
    if (!_engine.level.hasLiftableLid) return false;
    final tx = _engine.currentToiletX;
    final rimY = _engine.currentBowlRimY;
    final half = _engine.effectiveHalfWidth + 78;
    return (worldPos.dx - tx).abs() < half &&
        worldPos.dy >= rimY - 140 &&
        worldPos.dy <= WorldMetrics.floorY + 24;
  }

  void _tryToggleLid(Offset worldPos) {
    if (!_hitLiftableLid(worldPos)) return;
    _engine.toggleLid();
    _syncHudNotifiers();
    _hud.bumpFrame();
    widget.soundService.playUiTap();
  }

  void _onPanStart(DragStartDetails details) {
    if (_phase != GamePhase.playing) return;
    final screen = details.localPosition;
    final worldPos = WorldViewport.toWorld(screen, _canvasSize);
    _gestureStartScreen = screen;
    _gestureLastScreen = screen;
    _slingshotArmed = false;

    if (widget.mode == GameMode.splitDuel && worldPos.dx > 500.0) {
      _draggingP2Aim = true;
      _dragLastScreen = screen;
      _updateP2AimFromWorldPoint(worldPos);
      setState(() {});
      return;
    }
    _draggingP2Aim = false;
    _hud.isDraggingAim = true;
    _dragLastScreen = screen;

    final scheme = _localProgress.aimScheme;
    if (scheme == AimScheme.slingshot) {
      if (!isInSlingshotZone(worldPos)) {
        // Allow a tap on the bowl to lift the lid even outside the sling zone.
        _hud.isDraggingAim = false;
        return;
      }
      _slingshotStart = worldPos;
      _slingshotPull = worldPos;
      _lastSlingForceRatio = 0;
      _directKnobDrag = false;
    } else if (scheme == AimScheme.knob || scheme == AimScheme.tapToAim) {
      final knob = WorldViewport.arrowKnobWorld(_engine);
      final distToKnob = (worldPos - knob).distance;
      final distToNozzle = (worldPos - _engine.aimNozzleOrigin).distance;
      // Prefer direct aim-toward-finger; fall back to relative drag elsewhere.
      _directKnobDrag = distToKnob < 96.0 || distToNozzle < 150.0 ||
          worldPos.dx > 220.0;
      if (_directKnobDrag) {
        if (scheme == AimScheme.tapToAim && worldPos.dx > 210.0) {
          _engine.solveAimForWorldPoint(worldPos);
        } else {
          _updateAimFromWorldPoint(worldPos);
        }
      }
    } else {
      _directKnobDrag = false;
    }

    if (_localProgress.autoFlowOnAim && scheme != AimScheme.slingshot) {
      _engine.isFlowing = true;
    }
    setState(() {});
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_phase != GamePhase.playing) return;
    _gestureLastScreen = details.localPosition;
    if (_draggingP2Aim) {
      final worldPos =
          WorldViewport.toWorld(details.localPosition, _canvasSize);
      _updateP2AimFromWorldPoint(worldPos);
      setState(() {});
      return;
    }
    if (!_hud.isDraggingAim) return;
    final worldPos = WorldViewport.toWorld(details.localPosition, _canvasSize);
    final sens = _aimSens;

    if (_localProgress.aimScheme == AimScheme.slingshot &&
        _slingshotStart != null) {
      _slingshotPull = worldPos;
      final result = slingshotAimFromDrag(
        dragStart: _slingshotStart!,
        dragCurrent: worldPos,
        aimSnap: _localProgress.aimSnap,
        // Higher sensitivity → shorter pull reaches max force.
        softMaxPullPx: (150.0 / sens).clamp(90.0, 220.0),
      );
      final ticks = crossedForceTicks(
        previousRatio: _lastSlingForceRatio,
        nextRatio: result.forceRatio,
      );
      _lastSlingForceRatio = result.forceRatio;
      if (result.forceRatio > 0.04) _slingshotArmed = true;
      _engine.setAim(angleDeg: result.angleDeg, force: result.force);
      if (ticks.isNotEmpty &&
          _localProgress.hapticIntensity.enabled &&
          _localProgress.hapticsEnabled) {
        HapticFeedback.selectionClick();
      }
      setState(() {});
      return;
    }

    if (_directKnobDrag) {
      if (_localProgress.aimScheme == AimScheme.tapToAim &&
          worldPos.dx > 210.0) {
        _engine.solveAimForWorldPoint(worldPos);
      } else {
        _updateAimFromWorldPoint(worldPos);
      }
    } else if (_dragLastScreen != null &&
        _localProgress.aimScheme == AimScheme.knob) {
      final delta = details.localPosition - _dragLastScreen!;
      _dragLastScreen = details.localPosition;
      _engine.setAim(
        angleDeg: _engine.aimAngleDeg - delta.dy * 0.32 * sens,
        force: _engine.aimForce + delta.dx * 0.0032 * sens,
      );
    }
    setState(() {});
  }

  void _onPanEnd(DragEndDetails details) {
    final start = _gestureStartScreen;
    final last = _gestureLastScreen ?? start;
    final travel = (start != null && last != null)
        ? (last - start).distance
        : 999.0;
    final wasSlingArmed = _slingshotArmed;
    final worldAtEnd = last != null
        ? WorldViewport.toWorld(last, _canvasSize)
        : null;

    _hud.isDraggingAim = false;
    _draggingP2Aim = false;
    _directKnobDrag = false;
    _dragLastScreen = null;
    _slingshotStart = null;
    _slingshotPull = null;
    final slingRatio = _lastSlingForceRatio;
    _lastSlingForceRatio = 0;
    _slingshotArmed = false;
    _gestureStartScreen = null;
    _gestureLastScreen = null;

    // Tiny drag ≈ tap: lift lid or tap-to-aim.
    if (travel < 22.0 && worldAtEnd != null && _phase == GamePhase.playing) {
      if (_hitLiftableLid(worldAtEnd)) {
        _tryToggleLid(worldAtEnd);
        if (_localProgress.autoFlowOnAim) {
          _engine.isFlowing = false;
        }
        setState(() {});
        return;
      }
      if (_localProgress.aimScheme == AimScheme.tapToAim &&
          worldAtEnd.dx > 210.0) {
        _engine.solveAimForWorldPoint(worldAtEnd);
      }
    }

    // Slingshot: lift finger to fire the stream.
    if (wasSlingArmed && slingRatio > 0.04 && _phase == GamePhase.playing) {
      _engine.isFlowing = true;
      _syncHudNotifiers();
      if (_localProgress.hapticIntensity.enabled &&
          _localProgress.hapticsEnabled) {
        HapticFeedback.lightImpact();
      }
    } else if (_localProgress.autoFlowOnAim) {
      _engine.isFlowing = false;
    }
    setState(() {});
  }

  void _updateP2AimFromWorldPoint(Offset worldPos) {
    final origin = _engine.p2NozzleOrigin;
    final dx = origin.dx - worldPos.dx;
    final dy = origin.dy - worldPos.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dx > 8.0) {
      final deg = math.atan2(dy, dx) * 180.0 / math.pi;
      final force = ((dist - 50.0) / 88.0).clamp(
        WorldMetrics.minForce,
        WorldMetrics.maxForce,
      );
      _engine.setP2Aim(angleDeg: deg, force: force);
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (_phase != GamePhase.playing) return;
    final worldPos = WorldViewport.toWorld(details.localPosition, _canvasSize);
    if (_hitLiftableLid(worldPos)) {
      _tryToggleLid(worldPos);
      setState(() {});
      return;
    }
    if (_localProgress.aimScheme == AimScheme.tapToAim &&
        worldPos.dx > 210.0) {
      _engine.solveAimForWorldPoint(worldPos);
      setState(() {});
    }
  }

  void _updateAimFromWorldPoint(Offset worldPos) {
    final origin = _engine.aimNozzleOrigin;
    final dx = worldPos.dx - origin.dx;
    final dy = origin.dy - worldPos.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    // Aim toward the finger — even slight left-of-nozzle pulls clamp gently.
    if (dx.abs() > 4.0 || dy.abs() > 4.0) {
      final aimDx = dx < 12.0 ? 12.0 : dx;
      final deg = math.atan2(dy, aimDx) * 180.0 / math.pi;
      final force = ((dist - 40.0) / 100.0).clamp(
        WorldMetrics.minForce,
        WorldMetrics.maxForce,
      );
      _engine.setAim(angleDeg: deg, force: force);
    }
  }

  void _updateSandboxPhysics(PhysicsParams next) {
    _sandboxParams = next;
    _currentLevel = _buildLevel(1);
    _engine.currentPhysics = next;
    setState(() {});
  }

  void _cycleSandboxWorld() {
    widget.soundService.playUiTap();
    _sandboxWorldIndex =
        (_sandboxWorldIndex % LevelCatalog.allCampaignAndPuzzles.length) + 1;
    _currentLevel = _buildLevel(1);
    _engine.resetForLevel(_currentLevel);
    setState(() {});
  }

  void _addSandboxBumper() {
    widget.soundService.playUiTap();
    final idx = _sandboxBumpers.length;
    _sandboxBumpers.add(
      BumpCircle(
        center: Offset(440.0 + (idx % 3) * 90.0, 220.0 - (idx ~/ 3) * 70.0),
        radius: 24,
      ),
    );
    _currentLevel = _buildLevel(1);
    _engine.resetForLevel(_currentLevel);
    setState(() {});
  }

  void _addSandboxBouncePad() {
    widget.soundService.playUiTap();
    final i = _sandboxBouncePads.length;
    _sandboxBouncePads.add(
      BouncePad(center: Offset(420.0 + i * 55.0, 300.0 - i * 12.0)),
    );
    _currentLevel = _buildLevel(1);
    _engine.resetForLevel(_currentLevel);
    setState(() {});
  }

  void _addSandboxSplitter() {
    widget.soundService.playUiTap();
    final i = _sandboxSplitters.length;
    _sandboxSplitters.add(
      SplitterPrism(center: Offset(460.0 + i * 40.0, 240.0)),
    );
    _currentLevel = _buildLevel(1);
    _engine.resetForLevel(_currentLevel);
    setState(() {});
  }

  void _addSandboxSlowMo() {
    widget.soundService.playUiTap();
    final i = _sandboxSlowMo.length;
    _sandboxSlowMo.add(
      SlowMoBubbleZone(center: Offset(480.0 + i * 30.0, 260.0), radius: 64),
    );
    _currentLevel = _buildLevel(1);
    _engine.resetForLevel(_currentLevel);
    setState(() {});
  }

  void _addSandboxWindTunnel() {
    widget.soundService.playUiTap();
    final i = _sandboxWindTunnels.length;
    _sandboxWindTunnels.add(
      WindTunnel(
        rect: Rect.fromLTWH(380.0 + i * 20.0, 210.0, 160, 80),
        forceX: 520,
      ),
    );
    _currentLevel = _buildLevel(1);
    _engine.resetForLevel(_currentLevel);
    setState(() {});
  }

  void _addSandboxMirror() {
    widget.soundService.playUiTap();
    final idx = _sandboxMirrors.length;
    final y = 135.0 + (idx % 3) * 60.0;
    _sandboxMirrors.add(
      BounceSurface(
        start: Offset(430.0, y - 16),
        end: Offset(540.0, y + 12),
        restitution: 0.90,
        label: context.l10n.bounceBankMirror,
      ),
    );
    _currentLevel = _buildLevel(1);
    _engine.resetForLevel(_currentLevel);
    setState(() {});
  }

  void _clearSandboxProps() {
    widget.soundService.playUiTap();
    _sandboxBumpers.clear();
    _sandboxMirrors.clear();
    _sandboxProps.clear();
    _sandboxBouncePads.clear();
    _sandboxSplitters.clear();
    _sandboxSlowMo.clear();
    _sandboxWindTunnels.clear();
    _currentLevel = _buildLevel(1);
    _engine.resetForLevel(_currentLevel);
    setState(() {});
  }

  Future<void> _pickSandboxStreamDye() async {
    widget.soundService.playUiTap();
    final picked = await showColorPickerDialog(
      context,
      Color(_localProgress.customStreamColorValue),
      pickersEnabled: const <ColorPickerType, bool>{
        ColorPickerType.wheel: true,
        ColorPickerType.primary: true,
        ColorPickerType.accent: true,
      },
      title: Text(
        context.l10n.labStreamDyeTitle,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
      ),
      constraints: const BoxConstraints(
        minHeight: 340,
        minWidth: 300,
        maxWidth: 340,
      ),
    );
    if (!mounted) return;
    final updated = _localProgress.copyWith(
      equippedStream: StreamStyle.custom,
      unlockedStreams: {..._localProgress.unlockedStreams, StreamStyle.custom},
      customStreamColorValue: picked.toARGB32(),
    );
    setState(() => _localProgress = updated);
    widget.onProgressChanged(updated);
  }

  void _addSandboxDuck() {
    widget.soundService.playUiTap();
    final idx = _sandboxProps.length;
    final spec = PhysicsPropSpec(
      kind: PhysicsPropKind.rubberDuck,
      center: Offset(430.0 + (idx % 4) * 58.0, 260.0),
      radius: 17.0,
    );
    _sandboxProps.add(spec);
    _engine.addSandboxProp(spec);
    setState(() {});
  }

  void _addSandboxCupStack() {
    widget.soundService.playUiTap();
    final baseX = 520.0 + (_sandboxProps.length % 3) * 45.0;
    final specs = [
      PhysicsPropSpec(kind: PhysicsPropKind.cup, center: Offset(baseX - 15, 454)),
      PhysicsPropSpec(kind: PhysicsPropKind.cup, center: Offset(baseX + 15, 454)),
      PhysicsPropSpec(kind: PhysicsPropKind.cup, center: Offset(baseX, 422)),
    ];
    for (final s in specs) {
      _sandboxProps.add(s);
      _engine.addSandboxProp(s);
    }
    setState(() {});
  }

  Future<void> _exportSandboxCode() async {
    final code = LevelShareCodec.encode(
      worldIndex: _sandboxWorldIndex,
      physics: _sandboxParams,
      bumpers: _sandboxBumpers,
      mirrors: _sandboxMirrors,
    );
    unawaited(Clipboard.setData(ClipboardData(text: code)).catchError((_) {}));
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final dlgL10n = ctx.l10n;
        return AlertDialog(
        backgroundColor: AppColors.surface,
        titlePadding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
        contentPadding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
        actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        title: Text(
          dlgL10n.labShareTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Real scannable QR code for the course share string
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: PrettyQrView.data(
                    data: code,
                    decoration: const PrettyQrDecoration(
                      shape: PrettyQrSmoothSymbol(color: AppColors.ink),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SelectableText(
                code,
                style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(dlgL10n.done),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await ShareService.shareText(
                dlgL10n.labShareText(code),
              );
            },
            icon: const Icon(Icons.share_rounded, size: 16),
            label: Text(dlgL10n.share),
          ),
        ],
      );
      },
    );
  }

  void _claimMopBonus() {
    widget.soundService.handleEngineEvent(EngineEvent.mopSwipe);
    final updated = _localProgress.copyWith(coins: _localProgress.coins + 5);
    _localProgress = updated;
    widget.onProgressChanged(updated);
    setState(() {});
  }

  Future<void> _importSandboxCode() async {
    final controller = TextEditingController();
    final imported = await showDialog<CustomLabSetup>(
      context: context,
      builder: (ctx) {
        final dlgL10n = ctx.l10n;
        return AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(dlgL10n.labImportTitle),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: dlgL10n.labImportHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(dlgL10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final setup = LevelShareCodec.tryDecode(controller.text);
              Navigator.of(ctx).pop(setup);
            },
            child: Text(dlgL10n.load),
          ),
        ],
      );
      },
    );
    controller.dispose();
    if (imported == null || !mounted) return;
    _sandboxWorldIndex = imported.worldIndex;
    _sandboxParams = imported.physics;
    _sandboxBumpers
      ..clear()
      ..addAll(imported.bumpers);
    _sandboxMirrors
      ..clear()
      ..addAll(imported.mirrors);
    _currentLevel = _buildLevel(1);
    _engine.resetForLevel(_currentLevel);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasNext = widget.mode == GameMode.gauntlet ||
        widget.mode == GameMode.endless ||
        widget.mode == GameMode.stealth ||
        widget.mode == GameMode.burstPuzzle ||
        widget.mode == GameMode.bossRush ||
        widget.mode == GameMode.partyPass ||
        (_currentLevel.index < LevelCatalog.allCampaignAndPuzzles.length &&
            (widget.mode == GameMode.campaignSingle ||
                widget.mode == GameMode.classicSurvival));
    final hintBannerText = _localizedHint(l10n);
    final showHintBanner = hintBannerText != null &&
        hintBannerText.isNotEmpty &&
        _engine.elapsedSec < 4.5 &&
        _engine.totalEmitted == 0 &&
        _phase == GamePhase.playing &&
        widget.mode != GameMode.sandbox;

    final palette = RoomThemePalette.resolve(
      _localProgress.selectedTheme,
      _currentLevel.index,
    );
    final painterLabels = {
      'tapToLift': l10n.painterTapToLift,
      'bankMirror': l10n.painterBankMirror,
      'sleepZzz': l10n.painterSleepZzz,
      'sleepAlert': l10n.painterSleepAlert,
      'sleepHey': l10n.painterSleepHey,
    };

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (event) {
        if (event is KeyDownEvent) {
          _heldKeys.add(event.logicalKey);
          if (event.logicalKey == LogicalKeyboardKey.space &&
              _phase == GamePhase.playing) {
            _engine.isFlowing = true;
          } else if (event.logicalKey == LogicalKeyboardKey.keyL &&
              _phase == GamePhase.playing) {
            _engine.toggleLid();
          } else if (event.logicalKey == LogicalKeyboardKey.keyR &&
              _phase == GamePhase.playing) {
            _retryAttempt();
          } else if (event.logicalKey == LogicalKeyboardKey.keyP ||
              event.logicalKey == LogicalKeyboardKey.escape) {
            setState(() {
              _phase = _phase == GamePhase.playing
                  ? GamePhase.paused
                  : GamePhase.playing;
            });
          }
        } else if (event is KeyUpEvent) {
          _heldKeys.remove(event.logicalKey);
          if (event.logicalKey == LogicalKeyboardKey.space) {
            _engine.isFlowing = false;
          }
        }
      },
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            _canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
            // Phone landscape shells are often ~400–440 dp tall.
            final compact = constraints.maxHeight < 460;
            final phoneHudScale = clampHudScale(
              _localProgress.hudScale *
                  (constraints.maxHeight < 400
                      ? 0.82
                      : constraints.maxHeight < 460
                          ? 0.90
                          : 1.0),
            );
            final showSight = widget.mode == GameMode.sandbox
                ? _sandboxSightOn
                : _localProgress.showTrajectoryHint;

            return Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  onPanEnd: _onPanEnd,
                  onTapUp: _onTapUp,
                  child: RepaintBoundary(
                    child: _wrapFailDesaturate(
                      CustomPaint(
                        painter: BathroomPainter(
                          engine: _engine,
                          palette: palette,
                          ambientTime: _hud.ambientTime,
                          showTrajectoryHint: showSight ||
                              _localProgress.assistMode ||
                              _hud.isDraggingAim,
                          reducedMotion: _localProgress.reducedMotion,
                          isDraggingAim: _hud.isDraggingAim,
                          cameraShake: _hud.cameraShake,
                          cameraPunch: _feel.cameraPunch,
                          winPushIn: _feel.winPushIn,
                          streamBoost: _feel.streamBoost,
                          characterMood: _characterMood,
                          equippedHat: _localProgress.equippedHat,
                          equippedPet: _localProgress.equippedPet,
                          streamStyle: _localProgress.equippedStream,
                          customStreamColor:
                              Color(_localProgress.customStreamColorValue),
                          realClockSky: _localProgress.realClockSky,
                          streamShader: widget.shaderService?.streamShader,
                          rippleShader: widget.shaderService?.rippleShader,
                          ghostArc: widget.mode == GameMode.campaignSingle
                              ? _localProgress
                                  .bestArcByLevel[_currentLevel.index]
                              : null,
                          raceGhostEngine: _ghostEngine,
                          hintArc: _hintArc,
                          slingshotPullPoint: _slingshotPull,
                          streamPalette: ColorModePalette.forMode(
                            _localProgress.colorMode,
                          ),
                          backdropCache: _backdropCache,
                          quality: _quality,
                          resolveCallout: l10n.callout,
                          painterLabels: painterLabels,
                          repaint: _hud.frameTick,
                        ),
                        size: _canvasSize,
                      ),
                    ),
                  ),
                ),

                if (_quality.effective != GraphicsQuality.low)
                  ComboEdgeGlow(intensity: _feel.comboGlow),
                WinScreenFlash(intensity: _feel.winFlash),
                if (_feel.announcerSec > 0)
                  Center(
                    child: ComboAnnouncerBanner(
                      label: _comboAnnouncerLabel(l10n) ?? '',
                      progress: (_feel.announcerSec /
                              (_localProgress.reducedMotion ? 0.6 : 1.35))
                          .clamp(0.0, 1.0),
                      reducedMotion: _localProgress.reducedMotion,
                    ),
                  ),

                if (!_localProgress.reducedMotion &&
                    _quality.allows(Fx.weather) &&
                    (_currentLevel.scene == LevelScene.snow ||
                        _currentLevel.scene == LevelScene.alley ||
                        _currentLevel.scene == LevelScene.volcano))
                  IgnorePointer(
                    child: RepaintBoundary(
                      child: Newton(
                        key: ValueKey(_currentLevel.scene),
                        activeEffects: [
                          RainEffect(
                            particleConfiguration: ParticleConfiguration(
                              shape: CircleShape(),
                              size: _currentLevel.scene == LevelScene.alley
                                  ? const Size(3, 9)
                                  : const Size(6, 6),
                              color: SingleParticleColor(
                                color: _currentLevel.scene == LevelScene.snow
                                    ? Colors.white.withValues(alpha: 0.78)
                                    : _currentLevel.scene == LevelScene.volcano
                                        ? const Color(0xFFF97316)
                                            .withValues(alpha: 0.65)
                                        : AppColors.azure.withValues(alpha: 0.45),
                              ),
                            ),
                            effectConfiguration: const EffectConfiguration(
                              emitDuration: 95,
                              particlesPerEmit: 1,
                              minDuration: 1900,
                              maxDuration: 3400,
                              minFadeOutThreshold: 0.75,
                              maxFadeOutThreshold: 0.95,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Transform.scale(
                      scale: phoneHudScale,
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 6 : 10,
                          vertical: compact ? 2 : 6,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (widget.mode != GameMode.sandbox)
                                  RepaintBoundary(
                                    child: ListenableBuilder(
                                      listenable: _hud.lidOpen,
                                      builder: (context, _) => PauseLidControls(
                                        compact: compact,
                                        lidOpen: _hud.lidOpen.value,
                                        onFlipLid: _currentLevel.hasLiftableLid
                                            ? () {
                                                _engine.toggleLid();
                                                _syncHudNotifiers();
                                                _hud.bumpFrame();
                                                widget.soundService.playUiTap();
                                              }
                                            : null,
                                        onPause: () {
                                          widget.soundService.playUiTap();
                                          setState(
                                            () => _phase = GamePhase.paused,
                                          );
                                        },
                                      ),
                                    ),
                                  )
                                else
                                  const SizedBox.shrink(),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Center(
                                    child: RepaintBoundary(
                                      child: ListenableBuilder(
                                        listenable: Listenable.merge([
                                          _hud.lives,
                                          _hud.combo,
                                          _hud.endlessScore,
                                          _hud.blitzRemaining,
                                          _hud.blitzCleared,
                                          _hud.p1DuelFill,
                                          _hud.p2DuelFill,
                                          _hud.stealthNoise,
                                        ]),
                                        builder: (context, _) => _wrapTour(
                                          _tourBadgeKey,
                                          l10n.tourBadgeTitle,
                                          l10n.tourBadgeBody,
                                            Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (widget.mode ==
                                                    GameMode.gauntlet &&
                                                _gauntlet != null)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 4,
                                                ),
                                                child: GauntletPerkBar(
                                                  perks: _gauntlet!.perks,
                                                  round: _gauntlet!.round,
                                                  maxRounds:
                                                      _gauntlet!.maxRounds,
                                                  lives: _hud.lives.value,
                                                  isBoss:
                                                      _gauntlet!.isBossRound,
                                                ),
                                              ),
                                            StageStrip(
                                            level: _currentLevel,
                                            lives: _hud.lives.value,
                                            maxLives: widget.mode ==
                                                    GameMode.gauntlet
                                                ? math.max(
                                                    _maxLives,
                                                    _hud.lives.value,
                                                  )
                                                : (widget.mode ==
                                                        GameMode.bossRush
                                                    ? 5
                                                    : _maxLives),
                                            mode: widget.mode,
                                            endlessScore:
                                                _hud.endlessScore.value,
                                            comboStreak: _hud.combo.value,
                                            blitzRemainingSec:
                                                widget.mode == GameMode.blitz
                                                    ? _hud.blitzRemaining.value
                                                    : null,
                                            timeAttackElapsedSec: widget
                                                        .timeAttack ||
                                                    widget.challengeInvite
                                                            ?.mode ==
                                                        'timeAttack'
                                                ? _engine.elapsedSec
                                                : null,
                                            blitzCleared:
                                                _hud.blitzCleared.value,
                                            partyTurnLabel: widget.mode ==
                                                    GameMode.partyPass
                                                ? l10n.partyTurnPlayer(
                                                    _partyTurn,
                                                  )
                                                : null,
                                            p1DuelFill: widget.mode ==
                                                    GameMode.splitDuel
                                                ? _hud.p1DuelFill.value
                                                : null,
                                            p2DuelFill: widget.mode ==
                                                    GameMode.splitDuel
                                                ? _hud.p2DuelFill.value
                                                : null,
                                            stealthNoise: _engine.stealthMode
                                                ? _hud.stealthNoise.value
                                                : null,
                                            badgeLabelOverride:
                                                _hudBadgeLabel(l10n),
                                            reducedMotion:
                                                _localProgress.reducedMotion,
                                          ),
                                          ],
                                        ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                if (widget.mode == GameMode.sandbox &&
                                    widget.studioLevel == null)
                                  _SandboxTopControls(
                                    sightOn: _sandboxSightOn,
                                    panelOpen: _sandboxOpen,
                                    onCycleWorld: _cycleSandboxWorld,
                                    onToggleSight: () => setState(
                                      () =>
                                          _sandboxSightOn = !_sandboxSightOn,
                                    ),
                                    onTogglePanel: () => setState(
                                      () => _sandboxOpen = !_sandboxOpen,
                                    ),
                                    onResetBowl: () {
                                      _engine.resetForLevel(_currentLevel);
                                      setState(() {});
                                    },
                                    onBack: () =>
                                        Navigator.of(context).pop(),
                                  )
                                else
                                  RepaintBoundary(
                                    child: TopRightHud(
                                      key: _pouchKey,
                                      coins: _localProgress.coins,
                                      supplyCount: activeBoostKinds(
                                        _localProgress.supplies,
                                      ).fold<int>(
                                        0,
                                        (s, k) =>
                                            s +
                                            (_localProgress.supplies[k] ?? 0),
                                      ),
                                      pouchOpen: _pouchOpen,
                                      showPouch:
                                          widget.mode != GameMode.sandbox,
                                      compact: compact,
                                      onTogglePouch: () => setState(
                                        () => _pouchOpen = !_pouchOpen,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: RepaintBoundary(
                                child: ListenableBuilder(
                                  listenable: Listenable.merge([
                                    _hud.surgeFlash,
                                    _hud.isFlowing,
                                  ]),
                                  builder: (context, _) => _wrapTour(
                                    _tourTelemetryKey,
                                    l10n.tourPhysicsTitle,
                                    l10n.tourPhysicsBody,
                                    HudIdleFade(
                                      isFlowing: _hud.isFlowing.value,
                                      reducedMotion:
                                          _localProgress.reducedMotion,
                                      child: ConditionsStrip(
                                        physics: _engine.currentPhysics,
                                        surgeFlash:
                                            _hud.surgeFlash.value > 0,
                                        compact: compact,
                                        reducedMotion:
                                            _localProgress.reducedMotion,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Tutorial + gadget tips share the non-blocking coach-mark layer.
                ListenableBuilder(
                  listenable: _coach,
                  builder: (context, _) {
                    if (!_coach.isActive) return const SizedBox.shrink();
                    return CoachMarkLayer(
                      controller: _coach,
                      reducedMotion: _localProgress.reducedMotion,
                      onSkipAll: () {
                        if (widget.tutorialMode) {
                          widget.onTutorialSkipped?.call();
                        } else {
                          _dismissGadgetTip();
                          _coach.skipAll();
                        }
                      },
                    );
                  },
                ),

                if (_showHintChip &&
                    _phase == GamePhase.playing &&
                    _hintArc == null)
                  Positioned(
                    right: 12,
                    top: compact ? 110 : 128,
                    child: SafeArea(
                      bottom: false,
                      child: Material(
                        color: AppColors.surface.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(18),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.hintChipLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () => _activateHint(useAd: false),
                                child: Text(l10n.hintChipCoins(15)),
                              ),
                              if (widget.adService != null)
                                TextButton(
                                  onPressed: () => _activateHint(useAd: true),
                                  child: Text(l10n.hintChipWatchAd),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                if (showHintBanner)
                  Positioned(
                    bottom: compact ? 64 : 74,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.azure,
                              width: 1.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.border,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            hintBannerText,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                if (widget.mode == GameMode.sandbox &&
                    widget.studioLevel == null &&
                    _sandboxOpen)
                  Positioned(
                    top: compact ? 52 : 66,
                    right: 12,
                    child: SafeArea(
                      child: _SandboxPanel(
                        params: _sandboxParams,
                        onChanged: _updateSandboxPhysics,
                        onAddBumper: _addSandboxBumper,
                        onAddMirror: _addSandboxMirror,
                        onAddBouncePad: _addSandboxBouncePad,
                        onAddSplitter: _addSandboxSplitter,
                        onAddSlowMo: _addSandboxSlowMo,
                        onAddWindTunnel: _addSandboxWindTunnel,
                        onAddDuck: _addSandboxDuck,
                        onAddCups: _addSandboxCupStack,
                        onClearProps: _clearSandboxProps,
                        customDyeColor:
                            Color(_localProgress.customStreamColorValue),
                        onPickDye: _pickSandboxStreamDye,
                        onExportCode: _exportSandboxCode,
                        onImportCode: _importSandboxCode,
                      ),
                    ),
                  ),

                if (_localProgress.aimScheme == AimScheme.joystick &&
                    widget.mode != GameMode.splitDuel &&
                    _phase == GamePhase.playing)
                  Positioned(
                    left: _localProgress.leftHanded ? null : 16,
                    right: _localProgress.leftHanded ? 16 : null,
                    bottom: compact ? 74 : 84,
                    child: SafeArea(
                      top: false,
                      right: false,
                      child: Joystick(
                        mode: JoystickMode.all,
                        period: const Duration(milliseconds: 16),
                        includeInitialAnimation: false,
                        base: JoystickBase(
                          size: compact ? 84 : 96,
                          decoration: JoystickBaseDecoration(
                            middleCircleColor:
                                AppColors.surface.withValues(alpha: 0.78),
                            outerCircleColor:
                                AppColors.border.withValues(alpha: 0.65),
                            innerCircleColor:
                                AppColors.azure.withValues(alpha: 0.14),
                            drawArrows: true,
                          ),
                        ),
                        stick: JoystickStick(
                          size: compact ? 36 : 42,
                          decoration: JoystickStickDecoration(
                            color: AppColors.azure,
                          ),
                        ),
                        listener: (details) {
                          _joystickDelta = Offset(details.x, details.y);
                        },
                        onStickDragEnd: () {
                          _joystickDelta = Offset.zero;
                        },
                      ),
                    ),
                  ),

                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    top: false,
                    child: Transform.scale(
                      scale: phoneHudScale,
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          compact ? 8 : 12,
                          compact ? 2 : 6,
                          compact ? 8 : 12,
                          compact ? 8 : 10,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Align(
                              alignment: Alignment.center,
                              child: SupplyPouchTray(
                                supplies: widget.mode == GameMode.sandbox
                                    ? const {}
                                    : _localProgress.supplies,
                                open: _pouchOpen,
                                onUse: _useSupply,
                                reducedMotion: _localProgress.reducedMotion,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Builder(
                              builder: (context) {
                                final leftHanded = _localProgress.leftHanded;
                                final meters = RepaintBoundary(
                                  child: ListenableBuilder(
                                    listenable: Listenable.merge([
                                      _hud.bowlFill,
                                      _hud.bladder,
                                      _hud.messRatio,
                                      _hud.secondaryFill,
                                      _hud.stealthNoise,
                                      _hud.combo,
                                      _hud.isFlowing,
                                    ]),
                                    builder: (context, _) => _wrapTour(
                                      _tourMetersKey,
                                      l10n.tourMetersTitle,
                                      l10n.tourMetersBody,
                                      HudIdleFade(
                                        isFlowing: _hud.isFlowing.value,
                                        reducedMotion:
                                            _localProgress.reducedMotion,
                                        child: MetersCluster(
                                          key: _metersKey,
                                          bowlFill: _hud.bowlFill.value,
                                          bladder: _hud.bladder.value,
                                          messRatio: _hud.messRatio.value,
                                          targetKind: _currentLevel.targetKind,
                                          secondaryFill:
                                              _currentLevel.hasDualTarget
                                                  ? _hud.secondaryFill.value
                                                  : null,
                                          stealthNoise: _engine.stealthMode
                                              ? _hud.stealthNoise.value
                                              : null,
                                          bullseyeGlow: _hud.combo.value >= 5,
                                          compact: compact,
                                        ),
                                      ),
                                    ),
                                  ),
                                );

                                Widget flow;
                                if (widget.mode == GameMode.splitDuel) {
                                  flow = Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      RepaintBoundary(
                                        child: ListenableBuilder(
                                          listenable: Listenable.merge([
                                            _hud.isFlowing,
                                            _hud.patience,
                                          ]),
                                          builder: (context, _) => FlowCluster(
                                            isFlowing: _hud.isFlowing.value,
                                            toggleMode: false,
                                            patience: _hud.patience.value,
                                            pressureFlowEnabled: false,
                                            customLabel: l10n.p1Flow,
                                            customColor: AppColors.azure,
                                            compact: compact,
                                            reducedMotion:
                                                _localProgress.reducedMotion,
                                            onFlowChanged: (active) {
                                              if (_phase != GamePhase.playing) {
                                                return;
                                              }
                                              _engine.isFlowing = active;
                                              _syncHudNotifiers();
                                            },
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      FlowCluster(
                                        isFlowing: _engine.p2Flowing,
                                        toggleMode: false,
                                        patience: 1,
                                        pressureFlowEnabled: false,
                                        customLabel: l10n.p2Flow,
                                        customColor: AppColors.violet,
                                        compact: compact,
                                        reducedMotion:
                                            _localProgress.reducedMotion,
                                        onFlowChanged: (active) {
                                          if (_phase != GamePhase.playing) {
                                            return;
                                          }
                                          setState(
                                            () => _engine.p2Flowing = active,
                                          );
                                        },
                                      ),
                                    ],
                                  );
                                } else {
                                  flow = RepaintBoundary(
                                    child: ListenableBuilder(
                                      listenable: Listenable.merge([
                                        _hud.isFlowing,
                                        _hud.patience,
                                        _hud.angleDeg,
                                        _hud.force,
                                        _hud.frameTick,
                                      ]),
                                      builder: (context, _) => _wrapTour(
                                        _tourFlowKey,
                                        l10n.tourFlowTitle,
                                        l10n.tourFlowBody,
                                        FlowCluster(
                                          isFlowing: _hud.isFlowing.value,
                                          toggleMode:
                                              _localProgress.toggleFlowMode,
                                          patience: _hud.patience.value,
                                          flowPressure: _engine.flowPressure,
                                          pressureFlowEnabled: _localProgress
                                              .pressureFlowEnabled,
                                          burstMode: _engine.burstMode,
                                          burstCharge: _engine.burstCharge,
                                          isChargingBurst:
                                              _engine.isChargingBurst,
                                          angleDeg: _hud.angleDeg.value,
                                          force: _hud.force.value,
                                          compact: compact,
                                          reducedMotion:
                                              _localProgress.reducedMotion,
                                          onBurstRelease: () {
                                            if (_phase != GamePhase.playing) {
                                              return;
                                            }
                                            _engine.fireChargedBurst();
                                            _syncHudNotifiers();
                                            _hud.bumpFrame();
                                          },
                                          onPressureChanged: (p) {
                                            if (_phase != GamePhase.playing) {
                                              return;
                                            }
                                            _engine.setAim(pressure: p);
                                          },
                                          onFlowChanged: (active) {
                                            if (_phase != GamePhase.playing) {
                                              return;
                                            }
                                            if (_engine.burstMode) {
                                              _engine.isChargingBurst = active;
                                            } else {
                                              _engine.isFlowing = active;
                                            }
                                            _syncHudNotifiers();
                                          },
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                return Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: leftHanded
                                      ? [flow, meters]
                                      : [meters, flow],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                if (_flyingSupply != null)
                  SupplyFlyBurst(
                    kind: _flyingSupply!,
                    from: const Offset(200, 120),
                    to: const Offset(80, 280),
                    reducedMotion: _localProgress.reducedMotion,
                    onDone: () {
                      if (mounted) setState(() => _flyingSupply = null);
                    },
                  ),

                if (kDebugMode || PerfDebugGate.enabled)
                  PerfOverlay(particleCountListenable: _particleCount),

                if (widget.mode == GameMode.gauntlet &&
                    _gauntlet?.phase == GauntletPhase.perkOffer)
                  GauntletPerkPick(
                    offer: _gauntlet!.currentOffer,
                    reducedMotion: _localProgress.reducedMotion,
                    onPick: (p) {
                      widget.soundService.playUiTap();
                      _gauntlet!.pickPerk(p);
                      _advanceGauntletAfterPerk();
                    },
                    onRiskyLegendary: (curse, legendary) {
                      widget.soundService.playUiTap();
                      _gauntlet!.acceptRiskyDeal(
                        curse: curse,
                        legendaryPerk: legendary,
                      );
                      _advanceGauntletAfterPerk();
                    },
                    onRiskyDoubleCoins: (curse) {
                      widget.soundService.playUiTap();
                      _gauntlet!.acceptRiskyDeal(
                        curse: curse,
                        wantDoubleCoins: true,
                      );
                      _advanceGauntletAfterPerk();
                    },
                    onSkip: () {
                      widget.soundService.playUiTap();
                      _gauntlet!.skipPerkOffer();
                      _advanceGauntletAfterPerk();
                    },
                  )
                else if (widget.mode == GameMode.gauntlet &&
                    _gauntlet?.phase == GauntletPhase.summary)
                  GauntletSummary(
                    run: _gauntlet!,
                    bestDepth: _gauntlet!.weekly
                        ? _localProgress.weeklyGauntletBestDepth
                        : _localProgress.gauntletBestDepth,
                    isNewBest: _gauntletNewBest,
                    onDone: () => Navigator.of(context).pop(),
                    onRetry: () {
                      widget.soundService.playUiTap();
                      _startFreshGauntlet();
                      _lastResult = null;
                      _phase = GamePhase.playing;
                      setState(() {});
                    },
                  )
                else if (_phase != GamePhase.playing && !widget.tutorialMode)
                  GameOverlayModal(
                    phase: _phase,
                    failReason: _engine.failReason,
                    result: _lastResult,
                    livesLeft: _lives,
                    mode: widget.mode,
                    hasNextLevel: hasNext,
                    extraChanceStock:
                        _localProgress.stockOf(SupplyKind.extraChance),
                    coins: _localProgress.coins,
                    reducedMotion: _localProgress.reducedMotion,
                    progress: _localProgress,
                    level: _currentLevel,
                    isNewBestAccuracy: _isNewBestAccuracy,
                    isNewBestStars: _isNewBestStars,
                    unlockedChapterIndex: _unlockedChapterIndex,
                    xpBefore: _xpBefore,
                    xpGained: _xpGained,
                    timeAttackMedal: _timeAttackMedalEarned,
                    challengeInviteBuilder: _canChallengeFriend &&
                            _lastResult != null
                        ? () => ChallengeInvite(
                              mode: _challengeModeId(),
                              levelIndex: _currentLevel.index,
                              seed: _runSeed,
                              score: _lastResult!.score,
                              timeSec: _lastResult!.elapsedSec,
                              accuracy: _lastResult!.accuracy,
                              displayName: _localProgress.displayName,
                            )
                        : null,
                    onProgressChanged: (next) {
                      setState(() => _localProgress = next);
                      widget.onProgressChanged(next);
                      widget.soundService.sfxEnabled = next.sfxEnabled;
                      _quality.preference = next.graphicsQuality;
                    },
                    waitingPartyPassMessage: _partyWaitingMsg,
                    onStartPartyTurn2: _startPartyTurn2,
                    onClaimMopBonus: _claimMopBonus,
                    onStarPop: (i) {
                      widget.soundService
                          .handleEngineEvent(EngineEvent.coinPickup);
                    },
                    onUnlockBonusWheelAd: widget.adService != null
                        ? () async {
                            final ok = await widget.adService!.showRewardedAd(
                              progress: _localProgress,
                            );
                            if (!context.mounted) return false;
                            if (!ok) {
                              SplashToast.show(
                                context,
                                title: AdService.noAdMessage,
                              );
                              return false;
                            }
                            return true;
                          }
                        : null,
                    onDoubleCoinsAd: widget.adService != null &&
                            _lastResult != null &&
                            _lastResult!.coinsEarned > 0
                        ? () async {
                            final ok = await widget.adService!.showRewardedAd(
                              progress: _localProgress,
                            );
                            if (!context.mounted) return false;
                            if (!ok || _lastResult == null) {
                              SplashToast.show(
                                context,
                                title: AdService.noAdMessage,
                              );
                              return false;
                            }
                            final bonus = _lastResult!.coinsEarned;
                            widget.soundService
                                .handleEngineEvent(EngineEvent.coinPickup);
                            final updated = _localProgress.copyWith(
                              coins: _localProgress.coins + bonus,
                            );
                            setState(() => _localProgress = updated);
                            widget.onProgressChanged(updated);
                            return true;
                          }
                        : null,
                    onClaimBonusWheelPrize: (prize) {
                      final nextSupplies = {..._localProgress.supplies};
                      if (prize.supply != null) {
                        final cur = nextSupplies[prize.supply!] ?? 0;
                        nextSupplies[prize.supply!] =
                            (cur + 1).clamp(0, prize.supply!.maxStock);
                      }
                      widget.soundService
                          .handleEngineEvent(EngineEvent.coinPickup);
                      final updated = _localProgress.copyWith(
                        coins: _localProgress.coins + prize.coins,
                        supplies: nextSupplies,
                      );
                      setState(() => _localProgress = updated);
                      widget.onProgressChanged(updated);
                      if (!widget.soundService.testMode && mounted) {
                        final wheelL10n = context.l10n;
                        toastification.show(
                          context: context,
                          type: ToastificationType.success,
                          style: ToastificationStyle.minimal,
                          title: Text(wheelL10n.wheelBonusTitle),
                          description:
                              Text(_wheelPrizeLabel(wheelL10n, prize)),
                          autoCloseDuration: const Duration(seconds: 2),
                        );
                      }
                    },
                    onUseExtraChance: _useExtraChanceContinue,
                    onWatchAdContinue: widget.adService != null
                        ? () async {
                            final ok = await widget.adService!.showRewardedAd(
                              progress: _localProgress,
                            );
                            if (!context.mounted) return;
                            if (!ok) {
                              SplashToast.show(
                                context,
                                title: AdService.noAdMessage,
                              );
                              return;
                            }
                            setState(() {
                              _lives = 1;
                              _engine.resetForLevel(_currentLevel);
                              _lastResult = null;
                              _phase = GamePhase.playing;
                            });
                          }
                        : null,
                    onResume: () {
                      widget.soundService.playUiTap();
                      setState(() => _phase = GamePhase.playing);
                    },
                    onRetry: _retryAttempt,
                    onNext: _advanceNextLevel,
                    onMenu: () {
                      widget.soundService.playUiTap();
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SandboxTopControls extends StatelessWidget {
  const _SandboxTopControls({
    required this.sightOn,
    required this.panelOpen,
    required this.onCycleWorld,
    required this.onToggleSight,
    required this.onTogglePanel,
    required this.onResetBowl,
    required this.onBack,
  });

  final bool sightOn;
  final bool panelOpen;
  final VoidCallback onCycleWorld;
  final VoidCallback onToggleSight;
  final VoidCallback onTogglePanel;
  final VoidCallback onResetBowl;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SmallChipButton(
          icon: Icons.public_rounded,
          label: l10n.labWorldChip,
          active: false,
          onTap: onCycleWorld,
        ),
        const SizedBox(width: 6),
        _SmallChipButton(
          icon: sightOn ? Icons.visibility_rounded : Icons.visibility_off_rounded,
          label: l10n.labSightChip,
          active: sightOn,
          onTap: onToggleSight,
        ),
        const SizedBox(width: 6),
        _SmallChipButton(
          icon: Icons.tune_rounded,
          label: l10n.labPanelChip,
          active: panelOpen,
          onTap: onTogglePanel,
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: l10n.labResetTarget,
          child: _SmallChipButton(
            icon: Icons.refresh_rounded,
            label: '',
            active: false,
            onTap: onResetBowl,
          ),
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: l10n.labExitLab,
          child: _SmallChipButton(
            icon: Icons.close_rounded,
            label: '',
            active: false,
            onTap: onBack,
          ),
        ),
      ],
    );
  }
}

class _SmallChipButton extends StatelessWidget {
  const _SmallChipButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.azure : AppColors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: label.isEmpty ? 8 : 9,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? AppColors.azureLip : AppColors.border,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: active ? Colors.white : AppColors.ink,
              ),
              if (label.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: active ? Colors.white : AppColors.ink,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SandboxPanel extends StatelessWidget {
  const _SandboxPanel({
    required this.params,
    required this.onChanged,
    required this.onAddBumper,
    required this.onAddMirror,
    required this.onAddBouncePad,
    required this.onAddSplitter,
    required this.onAddSlowMo,
    required this.onAddWindTunnel,
    required this.onAddDuck,
    required this.onAddCups,
    required this.onClearProps,
    required this.customDyeColor,
    required this.onPickDye,
    required this.onExportCode,
    required this.onImportCode,
  });

  final PhysicsParams params;
  final ValueChanged<PhysicsParams> onChanged;
  final VoidCallback onAddBumper;
  final VoidCallback onAddMirror;
  final VoidCallback onAddBouncePad;
  final VoidCallback onAddSplitter;
  final VoidCallback onAddSlowMo;
  final VoidCallback onAddWindTunnel;
  final VoidCallback onAddDuck;
  final VoidCallback onAddCups;
  final VoidCallback onClearProps;
  final Color customDyeColor;
  final VoidCallback onPickDye;
  final VoidCallback onExportCode;
  final VoidCallback onImportCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 280),
      child: SingleChildScrollView(
        child: Container(
          width: 244,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1.5),
            boxShadow: const [
              BoxShadow(color: AppColors.border, offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SliderRow(
                label: l10n.labGravity,
                value: params.density,
                min: 0.4,
                max: 2.0,
                color: AppColors.gold,
                onChanged: (v) => onChanged(params.copyWith(density: v)),
              ),
              _SliderRow(
                label: l10n.labPressure,
                value: params.thrust,
                min: 0.6,
                max: 1.8,
                color: AppColors.azure,
                onChanged: (v) => onChanged(params.copyWith(thrust: v)),
              ),
              _SliderRow(
                label: l10n.labSpray,
                value: params.spread,
                min: 0.0,
                max: 0.9,
                color: AppColors.coral,
                onChanged: (v) => onChanged(params.copyWith(spread: v)),
              ),
              _SliderRow(
                label: l10n.labDraft,
                value: params.draft,
                min: -0.9,
                max: 0.9,
                color: AppColors.mint,
                onChanged: (v) => onChanged(params.copyWith(draft: v)),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onAddBumper,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(l10n.labAddBumper,
                          style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onAddMirror,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(l10n.labAddMirror,
                          style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: onPickDye,
                    tooltip: l10n.labStreamDye,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    icon: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: customDyeColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.ink, width: 1.2),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onClearProps,
                    icon: const Icon(Icons.delete_outline_rounded, size: 16),
                    tooltip: l10n.labClearProps,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onAddDuck,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(l10n.labAddDuck,
                          style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onAddCups,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(l10n.labAddCups,
                          style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onAddBouncePad,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(l10n.labAddBouncePad,
                          style: const TextStyle(fontSize: 9)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onAddSplitter,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(l10n.labAddSplitter,
                          style: const TextStyle(fontSize: 9)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onAddSlowMo,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(l10n.labAddSlowMo,
                          style: const TextStyle(fontSize: 9)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onAddWindTunnel,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(l10n.labAddWindTunnel,
                          style: const TextStyle(fontSize: 9)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: onExportCode,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        l10n.labCopyCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10.5),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: onImportCode,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        l10n.labLoadCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10.5),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 26,
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: AppColors.inkSecondary,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5.5),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 9),
              ),
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                activeColor: color,
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: 28,
            child: Text(
              value.toStringAsFixed(1),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
