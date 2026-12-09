import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';
import 'package:toastification/toastification.dart';

import 'live/live_services.dart';
import 'models/game_models.dart';
import 'onboarding/onboarding_config.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding/onboarding_flow.dart';
import 'services/ad_service.dart';
import 'services/music_service.dart';
import 'services/progress_repository.dart';
import 'services/shader_service.dart';
import 'services/sound_service.dart';
import 'theme/app_theme.dart';
import 'widgets/choose_progress_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Keep first frame fast: only progress + orientation before runApp.
  final repo = ProgressRepository();
  final initialProgress = await repo.load();

  final soundService = SoundService();
  final musicService = MusicService();
  unawaited(soundService.init());
  unawaited(musicService.init().then((_) {
    musicService.applyVolumes(
      master: initialProgress.masterVolume,
      music: initialProgress.musicVolume,
      ambience: initialProgress.ambienceVolume,
    );
    musicService.playMenu();
  }));

  final adService = AdService();
  unawaited(adService.init());
  final shaderService = ShaderService();
  unawaited(shaderService.init());

  // Live services start as no-ops; Firebase upgrade is async and never blocks.
  final liveServices = LiveServices.noop();
  liveServices.telemetry.setConsent(initialProgress.analyticsConsent);

  String? initialShortcut;
  try {
    const channel = MethodChannel('com.drrank1.splash/shortcuts');
    initialShortcut = await channel.invokeMethod<String>('getInitialShortcut');
  } catch (_) {
    // Non-Android / test environment
  }

  runApp(
    SplashApp(
      repository: repo,
      initialProgress: initialProgress,
      soundService: soundService,
      musicService: musicService,
      adService: adService,
      shaderService: shaderService,
      liveServices: liveServices,
      initialShortcut: initialShortcut,
    ),
  );

  unawaited(
    LiveServices.bootstrap().then((upgraded) {
      liveServices.auth = upgraded.auth;
      liveServices.cloudSave = upgraded.cloudSave;
      liveServices.leaderboards = upgraded.leaderboards;
      liveServices.telemetry = upgraded.telemetry
        ..setConsent(initialProgress.analyticsConsent);
      liveServices.remoteConfig = upgraded.remoteConfig;
      liveServices.crashReporting = upgraded.crashReporting;
      final choice = liveServices.sync.onNeedChoice;
      liveServices.sync
        ..auth = upgraded.auth
        ..store = upgraded.cloudSave
        ..onNeedChoice = choice;
    }),
  );
}

class SplashApp extends StatefulWidget {
  const SplashApp({
    super.key,
    required this.repository,
    required this.initialProgress,
    required this.soundService,
    required this.musicService,
    required this.liveServices,
    this.adService,
    this.shaderService,
    this.initialShortcut,
  });

  final ProgressRepository repository;
  final PlayerProgress initialProgress;
  final SoundService soundService;
  final MusicService musicService;
  final LiveServices liveServices;
  final AdService? adService;
  final ShaderService? shaderService;
  final String? initialShortcut;

  @override
  State<SplashApp> createState() => _SplashAppState();
}

class _SplashAppState extends State<SplashApp> with WidgetsBindingObserver {
  late PlayerProgress _progress;
  bool _pulsePlay = false;
  DateTime? _sessionStarted;
  final _navKey = GlobalKey<NavigatorState>();

  bool get _needsOnboarding =>
      _progress.onboardingVersion < OnboardingConfig.currentVersion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _progress = widget.initialProgress;
    _sessionStarted = DateTime.now();
    _syncSoundSettings();
    _syncOrientations();
    widget.liveServices.sync.onNeedChoice = _onCloudChoice;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_pullCloudIfSignedIn());
    });
  }

  Future<bool?> _onCloudChoice(PlayerProgress local, PlayerProgress remote) {
    final ctx = _navKey.currentContext;
    if (ctx == null) return Future.value(null);
    return showChooseProgressDialog(
      context: ctx,
      local: local,
      remote: remote,
    );
  }

  Future<void> _pullCloudIfSignedIn() async {
    if (!widget.liveServices.sync.isActive) return;
    final merged = await widget.liveServices.sync.pullAndMerge(_progress);
    if (merged != null && mounted) {
      _updateProgress(merged);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.liveServices.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      widget.musicService.pauseAll();
      if (_progress.adSessionIndex == 0) {
        _updateProgress(_progress.copyWith(adSessionIndex: 1));
      }
      final started = _sessionStarted;
      if (started != null) {
        final secs = DateTime.now().difference(started).inSeconds;
        if (secs > 0) {
          widget.liveServices.telemetry.sessionLength(secs);
        }
      }
      widget.liveServices.sync.scheduleUpload(_progress);
    } else if (state == AppLifecycleState.resumed) {
      widget.musicService.resumeAll();
      _sessionStarted = DateTime.now();
    }
  }

  void _syncOrientations() {
    SystemChrome.setPreferredOrientations(
      _progress.allowPortrait
          ? [
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
              DeviceOrientation.portraitUp,
            ]
          : [
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ],
    );
  }

  void _syncSoundSettings() {
    widget.soundService.sfxEnabled = _progress.sfxEnabled;
    widget.soundService.hapticsEnabled = _progress.hapticsEnabled;
    widget.soundService.hapticIntensity = _progress.hapticIntensity;
    widget.soundService.applyVolumes(
      master: _progress.masterVolume,
      sfx: _progress.sfxVolume,
    );
    widget.musicService.applyVolumes(
      master: _progress.masterVolume,
      music: _progress.musicVolume,
      ambience: _progress.ambienceVolume,
    );
  }

  void _updateProgress(PlayerProgress next) {
    final orientChanged = next.allowPortrait != _progress.allowPortrait;
    final consentChanged = next.analyticsConsent != _progress.analyticsConsent;
    final stamped = next.copyWith(
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    setState(() {
      _progress = stamped;
      _syncSoundSettings();
    });
    if (orientChanged) {
      _syncOrientations();
    }
    if (consentChanged) {
      widget.liveServices.telemetry.setConsent(stamped.analyticsConsent);
    }
    unawaited(widget.repository.save(stamped));
    widget.liveServices.sync.scheduleUpload(stamped);
  }

  Future<void> _resetStats() async {
    final reset = await widget.repository.resetStatsKeepSettings(_progress);
    if (!mounted) return;
    setState(() {
      _progress = reset;
      _syncSoundSettings();
    });
  }

  ThemeMode get _themeMode => switch (_progress.uiThemeMode) {
        AppUiThemeMode.system => ThemeMode.system,
        AppUiThemeMode.light => ThemeMode.light,
        AppUiThemeMode.dark => ThemeMode.dark,
      };

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: MaterialApp(
        navigatorKey: _navKey,
        title: 'Splash!',
        debugShowCheckedModeBanner: false,
        locale: _progress.localeCode == null
            ? null
            : Locale(_progress.localeCode!),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.buildLight(),
        darkTheme: AppTheme.buildDark(),
        themeMode: _themeMode,
        home: _needsOnboarding
            ? OnboardingFlow(
                progress: _progress,
                onProgressChanged: _updateProgress,
                soundService: widget.soundService,
                musicService: widget.musicService,
                adService: widget.adService,
                shaderService: widget.shaderService,
                onFinished: () {
                  setState(() => _pulsePlay = true);
                },
              )
            : HomeScreen(
                progress: _progress,
                soundService: widget.soundService,
                musicService: widget.musicService,
                adService: widget.adService,
                shaderService: widget.shaderService,
                liveServices: widget.liveServices,
                onProgressChanged: _updateProgress,
                onResetStats: _resetStats,
                initialShortcut: widget.initialShortcut,
                pulsePlay: _pulsePlay,
                onPulsePlayConsumed: () {
                  if (_pulsePlay) setState(() => _pulsePlay = false);
                },
              ),
      ),
    );
  }
}
