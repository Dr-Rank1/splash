import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';
import 'package:splash_arcade/live/live_services.dart';
import 'package:splash_arcade/main.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/onboarding/onboarding_config.dart';
import 'package:splash_arcade/services/ad_service.dart';
import 'package:splash_arcade/services/music_service.dart';
import 'package:splash_arcade/services/progress_repository.dart';
import 'package:splash_arcade/services/sound_service.dart';
import 'package:splash_arcade/screens/level_select_screen.dart';
import 'package:splash_arcade/theme/app_theme.dart';
import 'package:splash_arcade/widgets/hud/top_right_hud.dart';
import 'package:splash_arcade/widgets/result_overlay.dart';
import 'package:google_fonts/google_fonts.dart';

/// Light-mode goldens for key shells at landscape + portrait.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Allow network fonts in CI/dev; goldens still compare layout structure.
  GoogleFonts.config.allowRuntimeFetching = true;

  final progress = PlayerProgress.initial().copyWith(
    reducedMotion: true,
    onboardingVersion: OnboardingConfig.currentVersion,
    highestUnlockedLevel: 6,
    starsByLevel: {1: 3, 2: 2, 3: 1, 4: 3, 5: 2},
    coins: 120,
  );

  Future<void> pumpHome(WidgetTester tester, Size size) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      SplashApp(
        repository: ProgressRepository(),
        initialProgress: progress,
        soundService: SoundService(testMode: true),
        musicService: MusicService(testMode: true),
        adService: AdService(testMode: true),
        liveServices: LiveServices.noop(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
  }

  Widget wrapOverlay(Widget child, Size size) {
    return MaterialApp(
      theme: AppTheme.buildLight(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: true),
        child: Scaffold(body: child),
      ),
    );
  }

  for (final size in const [Size(800, 360), Size(360, 800)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('Home golden $tag', (tester) async {
      await pumpHome(tester, size);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home_$tag.png'),
      );
    });

    testWidgets('Level select golden $tag', (tester) async {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        wrapOverlay(
          LevelSelectScreen(
            progress: progress,
            soundService: SoundService(testMode: true),
            onProgressChanged: (_) {},
            adService: AdService(testMode: true),
          ),
          size,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/level_select_$tag.png'),
      );
    });

    testWidgets('HUD chrome golden $tag', (tester) async {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        wrapOverlay(
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TopRightHud(
                coins: 120,
                supplyCount: 3,
                pouchOpen: false,
                onTogglePouch: () {},
              ),
            ),
          ),
          size,
        ),
      );
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/hud_$tag.png'),
      );
    });

    testWidgets('Result win golden $tag', (tester) async {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        wrapOverlay(
          GameOverlayModal(
            phase: GamePhase.won,
            failReason: FailReason.none,
            result: LevelResult(
              levelIndex: 3,
              stars: 3,
              accuracy: 0.92,
              messPercent: 0.08,
              elapsedSec: 12,
              score: 1500,
              maxCombo: 10,
              bullseyeRatio: 0.6,
              coinsEarned: 45,
            ),
            livesLeft: 3,
            mode: GameMode.campaignSingle,
            hasNextLevel: true,
            extraChanceStock: 1,
            coins: 160,
            reducedMotion: true,
            onResume: () {},
            onRetry: () {},
            onNext: () {},
            onMenu: () {},
          ),
          size,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/result_win_$tag.png'),
      );
    });
  }
}
