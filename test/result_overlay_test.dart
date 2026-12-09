import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/theme/app_theme.dart';
import 'package:splash_arcade/widgets/result_overlay.dart';

Widget _wrap(Widget child, {Size size = const Size(800, 360)}) {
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

LevelResult _winResult({int stars = 3}) => LevelResult(
      levelIndex: 1,
      stars: stars,
      accuracy: 0.91,
      messPercent: 0.12,
      elapsedSec: 14.2,
      score: 1200,
      maxCombo: 8,
      bullseyeRatio: 0.55,
      coinsEarned: 40,
    );

void main() {
  testWidgets('win ceremony shows stage, stars, next and home', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 360));
    await tester.pumpWidget(
      _wrap(
        GameOverlayModal(
          phase: GamePhase.won,
          failReason: FailReason.none,
          result: _winResult(),
          livesLeft: 3,
          mode: GameMode.campaignSingle,
          hasNextLevel: true,
          extraChanceStock: 0,
          coins: 140,
          reducedMotion: true,
          onResume: () {},
          onRetry: () {},
          onNext: () {},
          onMenu: () {},
          isNewBestStars: true,
          isNewBestAccuracy: true,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.textContaining('Stage'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Next Level'), findsOneWidget);
    expect(find.byKey(const ValueKey('result_xp_bar_slot')), findsOneWidget);
  });

  testWidgets('lost attempt shows fail tip, hearts and big retry',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 360));
    await tester.pumpWidget(
      _wrap(
        GameOverlayModal(
          phase: GamePhase.lostAttempt,
          failReason: FailReason.messOverflow,
          result: null,
          livesLeft: 2,
          mode: GameMode.campaignSingle,
          hasNextLevel: true,
          extraChanceStock: 0,
          coins: 20,
          reducedMotion: true,
          onResume: () {},
          onRetry: () {},
          onNext: () {},
          onMenu: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mess'), findsOneWidget);
    expect(find.text('Too Much Mess!'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('lives left'), findsOneWidget);
  });

  testWidgets('game over offers continue ad, restart and home', (tester) async {
    var adTapped = false;
    await tester.binding.setSurfaceSize(const Size(800, 360));
    await tester.pumpWidget(
      _wrap(
        GameOverlayModal(
          phase: GamePhase.gameOver,
          failReason: FailReason.patienceOut,
          result: null,
          livesLeft: 0,
          mode: GameMode.campaignSingle,
          hasNextLevel: true,
          extraChanceStock: 1,
          coins: 100,
          reducedMotion: true,
          onResume: () {},
          onRetry: () {},
          onNext: () {},
          onMenu: () {},
          onUseExtraChance: () {},
          onWatchAdContinue: () async {
            adTapped = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Run Over!'), findsOneWidget);
    expect(find.text('Restart stage'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.textContaining('Extra Chance'), findsOneWidget);

    await tester.tap(find.textContaining('Watch Short Ad'));
    await tester.pump();
    expect(adTapped, isTrue);
  });
}
