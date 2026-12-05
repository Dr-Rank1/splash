import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../data/levels.dart';
import '../engine/physics_engine.dart';
import '../models/game_models.dart';
import '../painters/bathroom_painter.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/flow_controls.dart';
import '../widgets/result_overlay.dart';
import '../widgets/status_bars.dart';
import '../widgets/telemetry_hud.dart';

/// Main interactive gameplay screen with clean HUD, Supply Pouch, & Coins.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.mode,
    required this.initialLevelIndex,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
    this.onLevelWon,
  });

  final GameMode mode;
  final int initialLevelIndex;
  final PlayerProgress progress;
  final SoundService soundService;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final ValueChanged<LevelResult>? onLevelWon;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const int _maxLives = 3;

  late Ticker _ticker;
  Duration? _lastTick;
  double _ambientTime = 0.0;

  late LevelConfig _currentLevel;
  late PhysicsEngine _engine;
  late PlayerProgress _localProgress;

  GamePhase _phase = GamePhase.playing;
  int _lives = _maxLives;
  int _endlessStreak = 0;
  int _endlessScore = 0;
  LevelResult? _lastResult;

  double _surgeBannerSec = 0.0;
  double _cameraShake = 0.0;
  bool _pouchOpen = false;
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
  bool _sandboxSightOn = true;

  bool _draggingAim = false;
  bool _directKnobDrag = false;
  Offset? _dragLastScreen;
  Size _canvasSize = const Size(800, 450);

  final Set<LogicalKeyboardKey> _heldKeys = {};
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _localProgress = widget.progress;
    _currentLevel = _buildLevel(widget.initialLevelIndex);
    _engine = PhysicsEngine(level: _currentLevel);
    _ticker = createTicker(_onTick)..start();
    _initTiltControlIfEnabled();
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
            _engine.setAim(angleDeg: _engine.aimAngleDeg + delta * 0.65);
          }
        },
        onError: (_) {},
      );
    } catch (_) {
      // Safe fallback on desktop/test environments without sensors
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused ||
            state == AppLifecycleState.inactive) &&
        _phase == GamePhase.playing &&
        widget.mode != GameMode.sandbox) {
      setState(() {
        _engine.isFlowing = false;
        _phase = GamePhase.paused;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _accelSub?.cancel();
    _ticker.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  LevelConfig _buildLevel(int index) {
    return switch (widget.mode) {
      GameMode.campaignSingle ||
      GameMode.classicSurvival =>
        LevelCatalog.forCampaignIndex(index),
      GameMode.endless => LevelCatalog.endlessLevel(index),
      GameMode.sandbox => () {
          final template = LevelCatalog.forCampaignIndex(_sandboxWorldIndex);
          return LevelConfig(
            index: template.index,
            title: 'Lab • ${LevelCatalog.worldLabelForLevel(template.index)}',
            subtitle: 'Experiment freely across all 24 worlds!',
            scene: template.scene,
            targetKind: template.targetKind,
            outfit: template.outfit,
            stance: template.stance,
            toiletX: template.toiletX,
            bowlRimY: template.bowlRimY,
            bowlHalfWidth: template.bowlHalfWidth,
            deflectors: template.deflectors,
            physics: _sandboxParams,
            patienceDrainPerSec: 0.0,
            bladderCapacity: 50.0,
            maxMessDrops: 999999,
            targetBowlDrops: 999999,
          );
        }(),
    };
  }

  void _onTick(Duration elapsed) {
    final prev = _lastTick;
    _lastTick = elapsed;
    if (prev == null) return;
    final dt = (elapsed - prev).inMicroseconds / 1000000.0;
    if (dt <= 0) return;

    _ambientTime += dt;
    if (_surgeBannerSec > 0) {
      _surgeBannerSec = math.max(0.0, _surgeBannerSec - dt);
    }
    if (_cameraShake > 0.01) {
      _cameraShake *= math.exp(-dt * 14.0);
    } else {
      _cameraShake = 0.0;
    }

    if (_phase == GamePhase.playing) {
      _applyKeyboardAim(dt);
      _engine.step(dt);

      for (final evt in _engine.pendingEvents) {
        widget.soundService.handleEngineEvent(evt);
        if (evt == EngineEvent.physicsShifted) {
          _surgeBannerSec = 1.6;
          _cameraShake = 4.0;
        } else if (evt == EngineEvent.rimClink) {
          _cameraShake = math.max(_cameraShake, 1.8);
        } else if (evt == EngineEvent.attemptFailed) {
          _cameraShake = 5.5;
        }
      }
      _engine.pendingEvents.clear();

      if (_engine.isWon && _phase == GamePhase.playing) {
        _handleWin();
      } else if (_engine.failReason != FailReason.none &&
          _phase == GamePhase.playing) {
        _handleAttemptFail();
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _applyKeyboardAim(double dt) {
    if (_heldKeys.contains(LogicalKeyboardKey.arrowUp) ||
        _heldKeys.contains(LogicalKeyboardKey.keyW)) {
      _engine.setAim(angleDeg: _engine.aimAngleDeg + 46.0 * dt);
    }
    if (_heldKeys.contains(LogicalKeyboardKey.arrowDown) ||
        _heldKeys.contains(LogicalKeyboardKey.keyS)) {
      _engine.setAim(angleDeg: _engine.aimAngleDeg - 46.0 * dt);
    }
    if (_heldKeys.contains(LogicalKeyboardKey.arrowRight) ||
        _heldKeys.contains(LogicalKeyboardKey.keyD)) {
      _engine.setAim(force: _engine.aimForce + 0.55 * dt);
    }
    if (_heldKeys.contains(LogicalKeyboardKey.arrowLeft) ||
        _heldKeys.contains(LogicalKeyboardKey.keyA)) {
      _engine.setAim(force: _engine.aimForce - 0.55 * dt);
    }
  }

  void _handleWin() {
    var res = _engine.buildWinResult();
    var coinsEarned = 0;

    var updated = _localProgress.copyWith(
      totalFlushes: _localProgress.totalFlushes + 1,
    );

    if (widget.mode == GameMode.campaignSingle ||
        widget.mode == GameMode.classicSurvival) {
      final prevStars = updated.starsByLevel[res.levelIndex] ?? 0;
      final isFirstClear = prevStars == 0;
      if (isFirstClear) {
        coinsEarned = 20 + (res.stars - 1) * 5;
      } else {
        final newStars = math.max(0, res.stars - prevStars);
        coinsEarned = 8 + newStars * 5;
      }

      final prevAcc = updated.bestAccuracyByLevel[res.levelIndex] ?? 0.0;
      final nextUnlocked = math.max(
        updated.highestUnlockedLevel,
        (res.levelIndex + 1).clamp(1, LevelCatalog.campaign.length),
      );
      updated = updated.copyWith(
        highestUnlockedLevel: nextUnlocked,
        coins: updated.coins + coinsEarned,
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
      coinsEarned = 12 + (_endlessStreak * 2).clamp(0, 12);
      updated = updated.copyWith(
        coins: updated.coins + coinsEarned,
        endlessBestScore: math.max(updated.endlessBestScore, _endlessScore),
        endlessBestStreak: math.max(updated.endlessBestStreak, _endlessStreak),
      );
    }

    res = res.copyWith(coinsEarned: coinsEarned);
    _lastResult = res;
    _phase = GamePhase.won;
    _localProgress = updated;
    widget.onProgressChanged(updated);
    widget.onLevelWon?.call(res);
  }

  void _handleAttemptFail() {
    if (widget.mode == GameMode.sandbox) return;
    _lives--;
    if (_lives <= 0) {
      _phase = GamePhase.gameOver;
    } else {
      _phase = GamePhase.lostAttempt;
    }
  }

  void _useSupply(SupplyKind kind) {
    if (_phase != GamePhase.playing) return;
    final stock = _localProgress.stockOf(kind);
    if (stock <= 0) return;

    if (_engine.applySupplyBoost(kind)) {
      widget.soundService.playUiTap();
      final updated = _localProgress.copyWith(
        supplies: {
          ..._localProgress.supplies,
          kind: stock - 1,
        },
      );
      _localProgress = updated;
      _pouchOpen = false;
      widget.onProgressChanged(updated);
      setState(() {});
    }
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
    if (_phase == GamePhase.gameOver) {
      _lives = _maxLives;
      if (widget.mode == GameMode.classicSurvival) {
        _currentLevel = LevelCatalog.forCampaignIndex(1);
      } else if (widget.mode == GameMode.endless) {
        _endlessStreak = 0;
        _endlessScore = 0;
        _currentLevel = LevelCatalog.endlessLevel(1);
      }
    }
    _engine.resetForLevel(_currentLevel);
    _lastResult = null;
    _surgeBannerSec = 0.0;
    _phase = GamePhase.playing;
    setState(() {});
  }

  void _advanceNextLevel() {
    widget.soundService.playUiTap();
    final nextIdx = _currentLevel.index + 1;
    if (widget.mode == GameMode.endless) {
      _currentLevel = LevelCatalog.endlessLevel(nextIdx);
    } else {
      _currentLevel = LevelCatalog.forCampaignIndex(nextIdx);
    }
    _engine.resetForLevel(_currentLevel);
    _lastResult = null;
    _surgeBannerSec = 0.0;
    _phase = GamePhase.playing;
    setState(() {});
  }

  void _onPanStart(DragStartDetails details) {
    if (_phase != GamePhase.playing) return;
    final worldPos = WorldViewport.toWorld(details.localPosition, _canvasSize);
    final knob = WorldViewport.arrowKnobWorld(_engine);
    final distToKnob = (worldPos - knob).distance;

    _draggingAim = true;
    _dragLastScreen = details.localPosition;
    _directKnobDrag = distToKnob < 68.0 ||
        (worldPos - _engine.nozzleOrigin).distance < 115.0;

    if (_directKnobDrag) {
      _updateAimFromWorldPoint(worldPos);
    }
    if (_localProgress.autoFlowOnAim) {
      _engine.isFlowing = true;
    }
    setState(() {});
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_draggingAim || _phase != GamePhase.playing) return;
    if (_directKnobDrag) {
      final worldPos =
          WorldViewport.toWorld(details.localPosition, _canvasSize);
      _updateAimFromWorldPoint(worldPos);
    } else if (_dragLastScreen != null) {
      final delta = details.localPosition - _dragLastScreen!;
      _dragLastScreen = details.localPosition;
      _engine.setAim(
        angleDeg: _engine.aimAngleDeg - delta.dy * 0.25,
        force: _engine.aimForce + delta.dx * 0.0025,
      );
    }
    setState(() {});
  }

  void _onPanEnd(DragEndDetails details) {
    _draggingAim = false;
    _directKnobDrag = false;
    _dragLastScreen = null;
    if (_localProgress.autoFlowOnAim) {
      _engine.isFlowing = false;
    }
    setState(() {});
  }

  void _onTapUp(TapUpDetails details) {
    if (_phase != GamePhase.playing) return;
    final worldPos = WorldViewport.toWorld(details.localPosition, _canvasSize);
    final tx = _engine.currentToiletX;
    final rimY = _engine.currentBowlRimY;
    if ((worldPos.dx - tx).abs() < _engine.level.bowlHalfWidth + 68 &&
        worldPos.dy >= rimY - 115 &&
        worldPos.dy <= WorldMetrics.floorY + 12) {
      _engine.toggleLid();
      setState(() {});
    }
  }

  void _updateAimFromWorldPoint(Offset worldPos) {
    final origin = _engine.nozzleOrigin;
    final dx = worldPos.dx - origin.dx;
    final dy = origin.dy - worldPos.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dx > 8.0) {
      final deg = math.atan2(dy, dx) * 180.0 / math.pi;
      final force = ((dist - 52.0) / 92.0).clamp(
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
        (_sandboxWorldIndex % LevelCatalog.campaign.length) + 1;
    _currentLevel = _buildLevel(1);
    _engine.resetForLevel(_currentLevel);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hasNext = widget.mode == GameMode.endless ||
        (_currentLevel.index < LevelCatalog.campaign.length &&
            widget.mode != GameMode.sandbox);
    final showHintBanner = _currentLevel.hint != null &&
        _engine.elapsedSec < 4.5 &&
        _engine.totalEmitted == 0 &&
        _phase == GamePhase.playing &&
        widget.mode != GameMode.sandbox;

    final palette = RoomThemePalette.resolve(
      _localProgress.selectedTheme,
      _currentLevel.index,
    );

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
            final compact = constraints.maxHeight < 430;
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
                  child: CustomPaint(
                    painter: BathroomPainter(
                      engine: _engine,
                      palette: palette,
                      ambientTime: _ambientTime,
                      showTrajectoryHint: showSight,
                      reducedMotion: _localProgress.reducedMotion,
                      isDraggingAim: _draggingAim,
                      cameraShake: _cameraShake,
                    ),
                    size: _canvasSize,
                  ),
                ),

                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TelemetryHud(
                            physics: _engine.currentPhysics,
                            surgeFlash: _surgeBannerSec > 0,
                            compact: compact,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Center(
                              child: TopCenterBadge(
                                level: _currentLevel,
                                lives: _lives,
                                maxLives: _maxLives,
                                mode: widget.mode,
                                endlessScore: _endlessScore,
                                comboStreak: _engine.comboStreak,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (widget.mode == GameMode.sandbox)
                            _SandboxTopControls(
                              sightOn: _sandboxSightOn,
                              panelOpen: _sandboxOpen,
                              onCycleWorld: _cycleSandboxWorld,
                              onToggleSight: () => setState(
                                () => _sandboxSightOn = !_sandboxSightOn,
                              ),
                              onTogglePanel: () => setState(
                                () => _sandboxOpen = !_sandboxOpen,
                              ),
                              onResetBowl: () {
                                _engine.resetForLevel(_currentLevel);
                                setState(() {});
                              },
                              onBack: () => Navigator.of(context).pop(),
                            )
                          else
                            PatienceAndPauseHud(
                              patience: _engine.patience,
                              isFlowing: _engine.isFlowing,
                              lidOpen: _engine.lidOpen,
                              onFlipLid: (_currentLevel.hasLiftableLid &&
                                      (_currentLevel.startsWithLidClosed ||
                                          !_engine.lidOpen))
                                  ? () {
                                      _engine.toggleLid();
                                      setState(() {});
                                    }
                                  : null,
                              onQuickRestart: _retryAttempt,
                              onPause: () {
                                widget.soundService.playUiTap();
                                setState(() {
                                  _phase = GamePhase.paused;
                                });
                              },
                            ),
                        ],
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
                            _currentLevel.hint!,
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

                if (widget.mode == GameMode.sandbox && _sandboxOpen)
                  Positioned(
                    top: compact ? 52 : 66,
                    right: 12,
                    child: SafeArea(
                      child: _SandboxPanel(
                        params: _sandboxParams,
                        onChanged: _updateSandboxPhysics,
                      ),
                    ),
                  ),

                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          BottomMetersHud(
                            bowlFill: _engine.bowlFill,
                            bladder: _engine.bladder,
                            messRatio: _engine.messRatio,
                            angleDeg: _engine.aimAngleDeg,
                            force: _engine.aimForce,
                            targetLabel: _currentLevel.targetKind.gaugeLabel,
                            supplies: widget.mode == GameMode.sandbox
                                ? const {}
                                : _localProgress.supplies,
                            pouchOpen: _pouchOpen,
                            onTogglePouch: () =>
                                setState(() => _pouchOpen = !_pouchOpen),
                            onUseSupply: _useSupply,
                          ),
                          FlowButton(
                            isFlowing: _engine.isFlowing,
                            toggleMode: _localProgress.toggleFlowMode,
                            autoFlowOnAim: _localProgress.autoFlowOnAim,
                            urgentPulse: _engine.patience < 0.34 &&
                                widget.mode != GameMode.sandbox,
                            onFlowChanged: (active) {
                              if (_phase != GamePhase.playing) return;
                              setState(() {
                                _engine.isFlowing = active;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (_phase != GamePhase.playing)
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
                    onUseExtraChance: _useExtraChanceContinue,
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SmallChipButton(
          icon: Icons.public_rounded,
          label: 'WORLD',
          active: false,
          onTap: onCycleWorld,
        ),
        const SizedBox(width: 6),
        _SmallChipButton(
          icon: sightOn ? Icons.visibility_rounded : Icons.visibility_off_rounded,
          label: 'SIGHT',
          active: sightOn,
          onTap: onToggleSight,
        ),
        const SizedBox(width: 6),
        _SmallChipButton(
          icon: Icons.tune_rounded,
          label: 'LAB',
          active: panelOpen,
          onTap: onTogglePanel,
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: 'Reset Target',
          child: _SmallChipButton(
            icon: Icons.refresh_rounded,
            label: '',
            active: false,
            onTap: onResetBowl,
          ),
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: 'Exit Lab',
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
  });

  final PhysicsParams params;
  final ValueChanged<PhysicsParams> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 225,
      padding: const EdgeInsets.all(10),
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
            label: 'Density',
            value: params.density,
            min: 0.4,
            max: 2.0,
            color: AppColors.gold,
            onChanged: (v) => onChanged(params.copyWith(density: v)),
          ),
          _SliderRow(
            label: 'Thrust',
            value: params.thrust,
            min: 0.6,
            max: 1.8,
            color: AppColors.azure,
            onChanged: (v) => onChanged(params.copyWith(thrust: v)),
          ),
          _SliderRow(
            label: 'Spread',
            value: params.spread,
            min: 0.0,
            max: 0.9,
            color: AppColors.coral,
            onChanged: (v) => onChanged(params.copyWith(spread: v)),
          ),
          _SliderRow(
            label: 'Draft',
            value: params.draft,
            min: -0.9,
            max: 0.9,
            color: AppColors.mint,
            onChanged: (v) => onChanged(params.copyWith(draft: v)),
          ),
        ],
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
    return Row(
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
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 11),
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
          width: 30,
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
    );
  }
}
