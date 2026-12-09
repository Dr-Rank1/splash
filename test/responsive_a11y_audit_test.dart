import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';
import 'package:splash_arcade/live/live_services.dart';
import 'package:splash_arcade/main.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/onboarding/onboarding_config.dart';
import 'package:splash_arcade/screens/level_select_screen.dart';
import 'package:splash_arcade/screens/stats_settings_screen.dart';
import 'package:splash_arcade/services/ad_service.dart';
import 'package:splash_arcade/services/music_service.dart';
import 'package:splash_arcade/services/progress_repository.dart';
import 'package:splash_arcade/services/sound_service.dart';
import 'package:splash_arcade/theme/app_theme.dart';
import 'package:splash_arcade/ui/tokens/splash_tokens.dart';
import 'package:splash_arcade/widgets/result_overlay.dart';

/// Responsive shells + basic Semantics / contrast smoke.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final progress = PlayerProgress.initial().copyWith(
    reducedMotion: true,
    onboardingVersion: OnboardingConfig.currentVersion,
    highestUnlockedLevel: 8,
    allowPortrait: true,
    coins: 90,
  );

  const sizes = <Size>[
    Size(640, 360),
    Size(800, 360),
    Size(915, 412),
    Size(1280, 800),
    Size(360, 800),
  ];

  Future<void> pumpHome(
    WidgetTester tester,
    Size size, {
    double textScale = 1.0,
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: SplashApp(
          repository: ProgressRepository(),
          initialProgress: progress,
          soundService: SoundService(testMode: true),
          musicService: MusicService(testMode: true),
          adService: AdService(testMode: true),
          liveServices: LiveServices.noop(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
  }

  Widget wrap(Widget child, Size size, {double textScale = 1.0}) {
    return MaterialApp(
      theme: AppTheme.buildLight(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: child,
      ),
    );
  }

  for (final size in sizes) {
    testWidgets('Home no overflow at $size', (tester) async {
      await pumpHome(tester, size);
      expect(tester.takeException(), isNull);
      expect(find.text('PLAY'), findsOneWidget);
    });

    testWidgets('Home textScale 1.3 at $size', (tester) async {
      await pumpHome(tester, size, textScale: 1.3);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Level select no overflow 800x360 and 360x800', (tester) async {
    final sound = SoundService(testMode: true);
    for (final size in const [Size(800, 360), Size(360, 800)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        wrap(
          LevelSelectScreen(
            progress: progress,
            soundService: sound,
            onProgressChanged: (_) {},
          ),
          size,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Settings focusable controls have semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.binding.setSurfaceSize(const Size(800, 360));
    final sound = SoundService(testMode: true);
    await tester.pumpWidget(
      wrap(
        StatsSettingsScreen(
          progress: progress,
          soundService: sound,
          onProgressChanged: (_) {},
          onResetStats: () async {},
        ),
        const Size(800, 360),
      ),
    );
    await tester.pump();
    expect(find.byType(Semantics), findsWidgets);
    handle.dispose();
  });

  testWidgets('Home coins pill exposes semantics label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpHome(tester, const Size(800, 360));
    final coins = find.byKey(const ValueKey('home_coins_pill'));
    expect(coins, findsOneWidget);
    expect(tester.getSemantics(coins).label, contains('Coins'));
    handle.dispose();
  });

  testWidgets('light theme body ink contrast vs canvas >= 4.5', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildLight(),
        home: Builder(
          builder: (context) {
            final t = Theme.of(context).extension<SplashTokens>()!;
            final ratio = _contrastRatio(t.ink, t.canvas);
            expect(
              ratio,
              greaterThanOrEqualTo(4.5),
              reason: 'ink/canvas contrast $ratio',
            );
            final soft = _contrastRatio(t.inkSoft, t.canvas);
            expect(
              soft,
              greaterThanOrEqualTo(3.0),
              reason: 'inkSoft secondary contrast $soft',
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });

  testWidgets('Result overlay no overflow at portrait + textScale 1.3',
      (tester) async {
    const size = Size(360, 800);
    await tester.binding.setSurfaceSize(size);
    await tester.pumpWidget(
      wrap(
        GameOverlayModal(
          phase: GamePhase.won,
          failReason: FailReason.none,
          result: LevelResult(
            levelIndex: 1,
            stars: 2,
            accuracy: 0.8,
            messPercent: 0.1,
            elapsedSec: 20,
            score: 900,
            maxCombo: 4,
            bullseyeRatio: 0.4,
            coinsEarned: 30,
          ),
          livesLeft: 2,
          mode: GameMode.campaignSingle,
          hasNextLevel: true,
          extraChanceStock: 0,
          coins: 40,
          reducedMotion: true,
          onResume: () {},
          onRetry: () {},
          onNext: () {},
          onMenu: () {},
        ),
        size,
        textScale: 1.3,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(tester.takeException(), isNull);
  });
}

double _contrastRatio(Color a, Color b) {
  double lin(double c) {
    return c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  double lum(Color c) {
    return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
  }

  final l1 = lum(a);
  final l2 = lum(b);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}
