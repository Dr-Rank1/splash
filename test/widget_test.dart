import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';
import 'package:splash_arcade/live/live_services.dart';
import 'package:splash_arcade/main.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/onboarding/onboarding_config.dart';
import 'package:splash_arcade/screens/game_screen.dart';
import 'package:splash_arcade/services/ad_service.dart';
import 'package:splash_arcade/services/music_service.dart';
import 'package:splash_arcade/services/progress_repository.dart';
import 'package:splash_arcade/services/sound_service.dart';
import 'package:splash_arcade/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpLandscapeApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = ProgressRepository();
    final sound = SoundService(testMode: true);
    final ads = AdService(testMode: true);
    await tester.pumpWidget(
      SplashApp(
        repository: repo,
        initialProgress: PlayerProgress.initial().copyWith(
          reducedMotion: true,
          onboardingVersion: OnboardingConfig.currentVersion,
        ),
        soundService: sound,
        musicService: MusicService(testMode: true),
        adService: ads,
        liveServices: LiveServices.noop(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> tapMode(WidgetTester tester, String id) async {
    final finder = find.byKey(ValueKey('home_mode_$id'));
    // Horizontally scroll the mode carousel until the card is built/visible.
    for (var i = 0; i < 8 && finder.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(-180, 0));
      await tester.pump();
    }
    expect(finder, findsOneWidget);
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('Home -> Shop boost purchase -> Stages -> Level 1',
      (tester) async {
    final semHandle = tester.ensureSemantics();
    await pumpLandscapeApp(tester);

    expect(find.text('SPLASH!'), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
    expect(find.byKey(const ValueKey('home_coins_pill')), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const ValueKey('home_coins_pill'))).label,
      contains('30 Coins'),
    );
    semHandle.dispose();

    await tester.tap(find.byKey(const ValueKey('home_coins_pill')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Shop'), findsWidgets);
    await tester.tap(find.text('Boosts'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('25').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('5'), findsWidgets);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    await tapMode(tester, 'stages');

    expect(find.byKey(const ValueKey('stage_node_1')), findsOneWidget);
    expect(find.textContaining('Ch.2'), findsWidgets);
    await tester.tap(find.textContaining('Ch.2').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('stage_node_7')), findsOneWidget);

    await tester.tap(find.textContaining('Ch.1').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('stage_node_1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('stage_card_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('FLOW'), findsOneWidget);
    final flowFinder = find.text('FLOW');
    final gesture = await tester.startGesture(tester.getCenter(flowFinder));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('FLOWING!'), findsOneWidget);
    await gesture.moveBy(const Offset(24, -14));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('FLOWING!'), findsOneWidget);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('FLOW'), findsOneWidget);
  });

  testWidgets('PLAY continues into campaign stage', (tester) async {
    await pumpLandscapeApp(tester);
    await tester.tap(find.byKey(const ValueKey('home_play_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('FLOW'), findsOneWidget);
  });

  testWidgets('Physics Lab and Settings & Stats render cleanly', (tester) async {
    await pumpLandscapeApp(tester);

    await tapMode(tester, 'lab');

    expect(find.text('WORLD'), findsOneWidget);
    expect(find.text('SIGHT'), findsOneWidget);
    expect(find.text('+Bumper'), findsOneWidget);
    expect(find.text('+Duck'), findsOneWidget);
    expect(find.text('+Cups'), findsOneWidget);
    expect(find.byTooltip('Stream Color Dye'), findsOneWidget);
    expect(find.text('Copy Code'), findsOneWidget);
    await tester.tap(find.text('Copy Code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Share Lab Course'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byTooltip('Exit Lab'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.textContaining('PROFILE'), findsOneWidget);
    expect(find.text('Records'), findsOneWidget);
    expect(find.text('Profile'), findsWidgets);
    await tester.tap(find.text('Gameplay'));
    await tester.pump();
    expect(find.text('One-Thumb Auto-Flow'), findsOneWidget);
    expect(find.text('Remember Last Aim'), findsOneWidget);
    await tester.tap(find.text('Controls'));
    await tester.pump();
    expect(find.text('Tilt Phone to Aim'), findsOneWidget);
    expect(find.text('Aim style'), findsOneWidget);
  });

  testWidgets('Wardrobe & Stealth / Blitz / Trick & Dual UI navigate cleanly',
      (tester) async {
    await pumpLandscapeApp(tester);

    expect(find.byKey(const ValueKey('home_mode_stages')), findsOneWidget);
    expect(find.byKey(const ValueKey('home_mode_endless')), findsOneWidget);
    expect(find.byKey(const ValueKey('home_mode_daily')), findsOneWidget);

    await tapMode(tester, 'arcade');
    expect(find.text('Stealth'), findsOneWidget);
    expect(find.text('60s Blitz'), findsOneWidget);
    expect(find.text('2P Party'), findsOneWidget);
    expect(find.text('Boss Rush'), findsOneWidget);
    expect(find.text('Burst'), findsOneWidget);
    expect(find.text('How it works'), findsWidgets);
    await tester.tap(find.byTooltip('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byTooltip('Shop'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Shop'), findsWidgets);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pump();
  });

  testWidgets('Home has no overflow at key sizes', (tester) async {
    for (final size in const [
      Size(800, 360),
      Size(915, 412),
      Size(640, 360),
      Size(360, 800),
    ]) {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      final repo = ProgressRepository();
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(1.0)),
          child: SplashApp(
            repository: repo,
            initialProgress: PlayerProgress.initial().copyWith(
              reducedMotion: true,
              onboardingVersion: OnboardingConfig.currentVersion,
            ),
            soundService: SoundService(testMode: true),
            musicService: MusicService(testMode: true),
            adService: AdService(testMode: true),
            liveServices: LiveServices.noop(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'overflow at $size');
      expect(find.text('PLAY'), findsOneWidget);
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('Game HUD has no overflow at key sizes', (tester) async {
    for (final size in const [
      Size(800, 360),
      Size(915, 412),
      Size(640, 360),
      Size(360, 800),
    ]) {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      var progress =
          PlayerProgress.initial().copyWith(reducedMotion: true);
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(1.0)),
          child: MaterialApp(
            theme: AppTheme.buildLight(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: GameScreen(
              mode: GameMode.campaignSingle,
              initialLevelIndex: 1,
              progress: progress,
              soundService: SoundService(testMode: true),
              onProgressChanged: (p) => progress = p,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('FLOW'), findsOneWidget, reason: 'FLOW missing at $size');
      expect(tester.takeException(), isNull, reason: 'HUD overflow at $size');
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
