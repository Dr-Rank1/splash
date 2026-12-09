import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/data/levels.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';
import 'package:splash_arcade/live/live_services.dart';
import 'package:splash_arcade/main.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/screens/level_select_screen.dart';
import 'package:splash_arcade/services/ad_service.dart';
import 'package:splash_arcade/services/music_service.dart';
import 'package:splash_arcade/services/progress_repository.dart';
import 'package:splash_arcade/services/sound_service.dart';
import 'package:splash_arcade/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget wrap(PlayerProgress progress) {
    return MaterialApp(
      theme: AppTheme.buildLight(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: LevelSelectScreen(
        progress: progress,
        soundService: SoundService(testMode: true),
        onProgressChanged: (_) {},
        adService: AdService(testMode: true),
      ),
    );
  }

  testWidgets('node states: locked / current / completed', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final progress = PlayerProgress.initial().copyWith(
      reducedMotion: true,
      highestUnlockedLevel: 3,
      starsByLevel: const {1: 3, 2: 1},
    );

    await tester.pumpWidget(wrap(progress));
    await tester.pump();

    expect(find.byKey(const ValueKey('stage_node_1')), findsOneWidget);
    expect(find.byKey(const ValueKey('stage_node_2')), findsOneWidget);
    expect(find.byKey(const ValueKey('stage_node_3')), findsOneWidget);
    expect(find.byKey(const ValueKey('stage_node_4')), findsOneWidget);

    // Locked node shows padlock.
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);
    // Completed nodes show stars.
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
  });

  testWidgets('stage card opens with requirements and PLAY', (tester) async {
    tester.view.physicalSize = const Size(915, 412);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final progress = PlayerProgress.initial().copyWith(
      reducedMotion: true,
      highestUnlockedLevel: 2,
      starsByLevel: const {1: 2},
      bestAccuracyByLevel: const {1: 0.71},
    );

    await tester.pumpWidget(wrap(progress));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('stage_node_1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Morning Bathroom'), findsWidgets);
    expect(find.textContaining('Accuracy'), findsWidgets);
    expect(find.byKey(const ValueKey('stage_card_play')), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsWidgets);
  });

  testWidgets('level select has no overflow at key sizes', (tester) async {
    for (final size in const [
      Size(800, 360),
      Size(915, 412),
      Size(360, 800),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: size),
          child: wrap(
            PlayerProgress.initial().copyWith(reducedMotion: true),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'overflow at $size');
      expect(find.text('Stages'), findsOneWidget);
    }
    addTearDown(tester.view.resetPhysicalSize);
  });

  testWidgets('unlock rule unchanged via LevelCatalog helper', (tester) async {
    expect(LevelCatalog.isStageUnlocked(1, 1), isTrue);
    expect(LevelCatalog.isStageUnlocked(2, 1), isFalse);
    expect(
      LevelCatalog.isStageUnlocked(
        LevelCatalog.campaign.length + 1,
        1,
      ),
      isTrue,
    );
    expect(LevelCatalog.chapterCount, LevelCatalog.chapterTitles.length);
    expect(
      LevelCatalog.stagesPerChapter * LevelCatalog.chapterCount,
      greaterThanOrEqualTo(LevelCatalog.allCampaignAndPuzzles.length),
    );
  });

  testWidgets('home Stages still opens map', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      SplashApp(
        repository: ProgressRepository(),
        initialProgress: PlayerProgress.initial().copyWith(
          reducedMotion: true,
          onboardingVersion: 1,
        ),
        soundService: SoundService(testMode: true),
        musicService: MusicService(testMode: true),
        adService: AdService(testMode: true),
        liveServices: LiveServices.noop(),
      ),
    );
    await tester.pump();
    final stages = find.byKey(const ValueKey('home_mode_stages'));
    await tester.tap(stages);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('stage_node_1')), findsOneWidget);
  });
}
