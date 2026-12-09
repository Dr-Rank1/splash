import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../data/levels.dart';
import '../engine/physics_engine.dart';
import '../l10n/l10n_ext.dart';
import '../live/force_update.dart';
import '../live/live_services.dart';
import '../models/game_models.dart';
import '../services/ad_service.dart';
import '../services/music_service.dart';
import '../services/shader_service.dart';
import '../services/sound_service.dart';
import '../widgets/cloud_backup_card.dart';
import '../ui/components/splash_button.dart';
import '../ui/tokens/splash_tokens.dart';
import '../meta/meta_progress.dart';
import '../widgets/how_to_play_sheet.dart';
import '../widgets/meta/home_mission_peek.dart';
import '../widgets/meta/login_calendar_sheet.dart';
import '../widgets/meta/missions_sheet.dart';
import '../widgets/route_transitions.dart';
import 'game_screen.dart';
import 'home/arcade_mode_screen.dart';
import 'home/home_background.dart';
import 'home/home_brand_panel.dart';
import 'home/home_event_banner.dart';
import 'home/home_mode_carousel.dart';
import 'home/home_play_panel.dart';
import 'home/home_shop_actions.dart';
import 'home/home_top_bar.dart';
import 'challenge_enter_screen.dart';
import 'level_select_screen.dart';
import 'level_studio/level_studio_hub.dart';
import 'shop/shop_tabs.dart';
import 'stats_settings_screen.dart';

/// Top-tier arcade hub: live preview, PLAY continue, mode carousel, arcade grid.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.progress,
    required this.soundService,
    this.musicService,
    required this.onProgressChanged,
    required this.onResetStats,
    this.adService,
    this.shaderService,
    this.liveServices,
    this.initialShortcut,
    this.pulsePlay = false,
    this.onPulsePlayConsumed,
  });

  final PlayerProgress progress;
  final SoundService soundService;
  final MusicService? musicService;
  final AdService? adService;
  final ShaderService? shaderService;
  final LiveServices? liveServices;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final Future<void> Function() onResetStats;
  final String? initialShortcut;

  /// Soft pulse on PLAY after first-run onboarding.
  final bool pulsePlay;
  final VoidCallback? onPulsePlayConsumed;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final PhysicsEngine _previewEngine;
  late final Ticker _ticker;
  Duration? _lastTick;
  double _ambientTime = 0.0;
  Offset _parallax = Offset.zero;
  StreamSubscription<AccelerometerEvent>? _accelSub;

  @override
  void initState() {
    super.initState();
    final previewLevel =
        LevelCatalog.forCampaignIndex(widget.progress.highestUnlockedLevel);
    _previewEngine = PhysicsEngine(level: previewLevel);
    _previewEngine.setAim(angleDeg: 32, force: 0.49);
    _ticker = createTicker(_onTick)..start();
    widget.musicService?.playMenu();
    _bindParallax();
    final fresh = MetaProgress.ensureFresh(widget.progress);
    if (fresh.missionsDayKey != widget.progress.missionsDayKey ||
        fresh.missionsWeekKey != widget.progress.missionsWeekKey ||
        widget.progress.dailyMissionsJson.isEmpty ||
        widget.progress.weeklyMissionsJson.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onProgressChanged(fresh);
      });
    }
    if (widget.initialShortcut != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.initialShortcut == 'daily') {
          _openGame(GameMode.daily, 1);
        } else if (widget.initialShortcut == 'endless') {
          _openGame(GameMode.endless, 1);
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_maybeForceUpdate());
    });
  }

  Future<void> _maybeForceUpdate() async {
    final live = widget.liveServices;
    if (live == null || !mounted) return;
    final min = live.remoteConfig.minAppVersion;
    if (min == '0.0.0' || min.isEmpty) return;
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      if (!isBelowMinVersion(info.version, min)) return;
      final l10n = context.l10n;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.forceUpdateTitle),
          content: Text(l10n.forceUpdateBody),
        ),
      );
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress.reducedMotion != widget.progress.reducedMotion ||
        oldWidget.progress.graphicsQuality != widget.progress.graphicsQuality) {
      _bindParallax();
    }
  }

  void _bindParallax() {
    _accelSub?.cancel();
    _accelSub = null;
    final allow = !widget.progress.reducedMotion &&
        widget.progress.graphicsQuality != GraphicsQuality.low;
    if (!allow) {
      _parallax = Offset.zero;
      return;
    }
    try {
      _accelSub = accelerometerEventStream().listen((event) {
        if (!mounted) return;
        final target = Offset(
          (event.x / 12).clamp(-1.0, 1.0),
          (event.y / 12).clamp(-1.0, 1.0),
        );
        setState(() {
          _parallax = Offset.lerp(_parallax, target, 0.12) ?? target;
        });
      });
    } catch (_) {
      // Sensors unavailable (tests / desktop).
      _accelSub = null;
    }
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _previewEngine.dispose();
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final prev = _lastTick;
    _lastTick = elapsed;
    if (prev == null) return;
    final dt = (elapsed - prev).inMicroseconds / 1000000.0;
    _ambientTime += dt;
    widget.musicService?.tick(dt);
    if (!widget.progress.reducedMotion && mounted) {
      setState(() {});
    }
  }

  bool get _reducedMotion => widget.progress.reducedMotion;

  void _openGame(
    GameMode mode,
    int initialLevel, {
    bool startTour = false,
    bool tutorialMode = false,
    bool gauntletWeekly = false,
    Offset? origin,
  }) {
    widget.soundService.playUiTap();
    widget.onPulsePlayConsumed?.call();
    final useWipe = mode == GameMode.campaignSingle ||
        mode == GameMode.classicSurvival ||
        origin != null;
    final game = GameScreen(
      mode: mode,
      initialLevelIndex: initialLevel,
      progress: widget.progress,
      soundService: widget.soundService,
      musicService: widget.musicService,
      adService: widget.adService,
      shaderService: widget.shaderService,
      liveServices: widget.liveServices,
      onProgressChanged: widget.onProgressChanged,
      startTour: startTour && !tutorialMode,
      tutorialMode: tutorialMode,
      gauntletWeekly: gauntletWeekly,
    );
    final route = useWipe
        ? waterWipePageRoute<void>(
            game,
            origin: origin,
            reducedMotion: _reducedMotion,
          )
        : splashPageRoute<void>(game);
    Navigator.of(context).push(route);
  }

  void _openLevelSelect({Offset? origin}) {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      waterWipePageRoute<void>(
        LevelSelectScreen(
          progress: widget.progress,
          soundService: widget.soundService,
          musicService: widget.musicService,
          adService: widget.adService,
          shaderService: widget.shaderService,
          liveServices: widget.liveServices,
          onProgressChanged: widget.onProgressChanged,
        ),
        origin: origin,
        reducedMotion: _reducedMotion,
      ),
    );
  }

  void _openStatsSettings() {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      splashPageRoute<void>(
        StatsSettingsScreen(
          progress: widget.progress,
          soundService: widget.soundService,
          onProgressChanged: widget.onProgressChanged,
          onResetStats: widget.onResetStats,
          liveServices: widget.liveServices,
        ),
      ),
    );
  }

  Future<void> _openLeaderboards() async {
    widget.soundService.playUiTap();
    final live = widget.liveServices;
    if (live == null) return;
    if (!live.leaderboards.isSignedIn) {
      await live.leaderboards.signIn();
    }
    await live.leaderboards.syncFromProgress(widget.progress);
    await live.leaderboards.showLeaderboards();
  }

  void _openArcade({Offset? origin}) {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      waterWipePageRoute<void>(
        ArcadeModeScreen(
          progress: widget.progress,
          onSelect: (mode, {bool gauntletWeekly = false}) => _openGame(
            mode,
            1,
            origin: origin,
            gauntletWeekly: gauntletWeekly,
          ),
        ),
        origin: origin,
        reducedMotion: _reducedMotion,
      ),
    );
  }

  void _openSupplyBag({ShopRailTab initialTab = ShopRailTab.featured}) {
    openHomeSupplyBag(
      context: context,
      progress: widget.progress,
      soundService: widget.soundService,
      onProgressChanged: widget.onProgressChanged,
      adService: widget.adService,
      initialTab: initialTab,
    );
  }

  void _openLocker() {
    openHomeLocker(
      context: context,
      progress: widget.progress,
      soundService: widget.soundService,
      onProgressChanged: widget.onProgressChanged,
    );
  }

  void _openHowToPlay() {
    widget.soundService.playUiTap();
    showDialog<void>(
      context: context,
      builder: (ctx) => HowToPlayDialog(
        onStartTour: () {
          Navigator.of(ctx).pop();
          _openGame(GameMode.campaignSingle, 1, tutorialMode: true);
        },
      ),
    );
  }

  void _onModeSelected(HomeModeId id, Offset? origin) {
    switch (id) {
      case HomeModeId.stages:
        _openLevelSelect(origin: origin);
      case HomeModeId.endless:
        _openGame(GameMode.endless, 1, origin: origin);
      case HomeModeId.daily:
        _openGame(GameMode.daily, 1, origin: origin);
      case HomeModeId.arcade:
        _openArcade(origin: origin);
      case HomeModeId.lab:
        _openLevelStudio(origin: origin);
      case HomeModeId.duel:
        _openGame(GameMode.splitDuel, 1, origin: origin);
      case HomeModeId.challenge:
        _openChallengeEnter(origin: origin);
    }
  }

  void _openLevelStudio({Offset? origin}) {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      waterWipePageRoute<void>(
        LevelStudioHub(
          progress: widget.progress,
          soundService: widget.soundService,
          musicService: widget.musicService,
          adService: widget.adService,
          shaderService: widget.shaderService,
          onProgressChanged: widget.onProgressChanged,
        ),
        origin: origin,
        reducedMotion: _reducedMotion,
      ),
    );
  }

  void _openChallengeEnter({Offset? origin}) {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      waterWipePageRoute<void>(
        ChallengeEnterScreen(
          progress: widget.progress,
          soundService: widget.soundService,
          musicService: widget.musicService,
          adService: widget.adService,
          shaderService: widget.shaderService,
          onProgressChanged: widget.onProgressChanged,
        ),
        origin: origin,
        reducedMotion: _reducedMotion,
      ),
    );
  }

  void _playContinue(Offset origin) {
    final level = widget.progress.highestUnlockedLevel.clamp(
      1,
      LevelCatalog.allCampaignAndPuzzles.length,
    );
    _openGame(GameMode.campaignSingle, level, origin: origin);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: t.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          HomeBackground(
            engine: _previewEngine,
            progress: widget.progress,
            ambientTime: _ambientTime,
            parallax: _parallax,
            l10n: l10n,
            shaderService: widget.shaderService,
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, shellConstraints) {
                final short = shellConstraints.maxHeight < 400;
                final padY = short ? t.space1 : t.space3;
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    t.space4,
                    padY,
                    t.space4,
                    padY,
                  ),
                  child: Column(
                    children: [
                      HomeTopBar(
                        progress: widget.progress,
                        onOpenShop: _openSupplyBag,
                        onOpenLocker: _openLocker,
                        onOpenSettings: _openStatsSettings,
                        onOpenDailyChest: () =>
                            _openSupplyBag(initialTab: ShopRailTab.free),
                      ),
                      SizedBox(height: short ? t.space1 : t.space3),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            // 640×360 shell is ~608 wide after padding — keep row layout.
                            final wide = constraints.maxWidth >= 560;
                            if (wide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: HomeBrandPanel(
                                      progress: widget.progress,
                                      onLogoTap: () =>
                                          widget.soundService.playUiTap(),
                                    ),
                                  ),
                                  SizedBox(width: t.space5),
                                  Expanded(
                                    flex: 6,
                                    child: HomePlayPanel(
                                      progress: widget.progress,
                                      onPlay: _playContinue,
                                      onModeSelected: _onModeSelected,
                                      pulsePlay: widget.pulsePlay,
                                    ),
                                  ),
                                ],
                              );
                            }
                            return SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: constraints.maxHeight,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    HomeBrandPanel(
                                      progress: widget.progress,
                                      onLogoTap: () =>
                                          widget.soundService.playUiTap(),
                                      compact: true,
                                    ),
                                    SizedBox(height: t.space4),
                                    HomePlayPanel(
                                      progress: widget.progress,
                                      onPlay: _playContinue,
                                      onModeSelected: _onModeSelected,
                                      compact: true,
                                      pulsePlay: widget.pulsePlay,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      if (!short) ...[
                        SizedBox(height: t.space2),
                        HomeMissionPeek(
                          progress: widget.progress,
                          onOpenMissions: () {
                            widget.soundService.playUiTap();
                            showMissionsSheet(
                              context: context,
                              progress: widget.progress,
                              onProgressChanged: widget.onProgressChanged,
                              soundService: widget.soundService,
                              adService: widget.adService,
                            );
                          },
                          onOpenLogin: () {
                            widget.soundService.playUiTap();
                            showLoginCalendarSheet(
                              context: context,
                              progress: widget.progress,
                              onProgressChanged: widget.onProgressChanged,
                              soundService: widget.soundService,
                            );
                          },
                        ),
                      ],
                      if (widget.liveServices != null &&
                          widget.progress.highestUnlockedLevel >= 5) ...[
                        SizedBox(height: t.space1),
                        CloudBackupCard(
                          progress: widget.progress,
                          live: widget.liveServices!,
                          onProgressChanged: widget.onProgressChanged,
                          compact: true,
                        ),
                      ],
                      SizedBox(height: short ? 2 : t.space2),
                      Row(
                        children: [
                          SplashButton(
                            variant: SplashButtonVariant.secondary,
                            size: SplashButtonSize.s,
                            onPressed: _openHowToPlay,
                            onPlaySfx: widget.soundService.playUiTap,
                            child: Text(l10n.howToPlay),
                          ),
                          if (widget.liveServices?.leaderboards.isSignedIn ==
                              true) ...[
                            SizedBox(width: t.space2),
                            SplashButton(
                              variant: SplashButtonVariant.secondary,
                              size: SplashButtonSize.s,
                              onPressed: _openLeaderboards,
                              onPlaySfx: widget.soundService.playUiTap,
                              child: Text(l10n.leaderboards),
                            ),
                          ],
                          SizedBox(width: t.space3),
                          Expanded(
                            child: HomeEventBanner(
                              config: widget
                                  .liveServices?.remoteConfig.eventBanner,
                              enabled: widget.liveServices?.remoteConfig
                                      .featureEnabled('event_banner') ==
                                  true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
