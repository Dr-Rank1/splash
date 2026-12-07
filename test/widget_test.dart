import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/main.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/services/ad_service.dart';
import 'package:splash_arcade/services/progress_repository.dart';
import 'package:splash_arcade/services/sound_service.dart';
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
    expect(AdService.androidGameId, '6239442');
    expect(AdService.iosGameId, '6239443');
    await tester.pumpWidget(
      SplashApp(
        repository: repo,
        initialProgress: PlayerProgress.initial(),
        soundService: sound,
        adService: ads,
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('Home -> Supply Bag purchase -> Stages -> Level 1',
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

    // Open Supply Bag and buy Extra Time (25 coins -> 5 coins left)
    await tester.tap(find.byKey(const ValueKey('home_coins_pill')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Supply Bag'), findsOneWidget);
    await tester.tap(find.text('25').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('5 Coins'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    // Open Stage selector & switch chapters cleanly
    await tester.tap(find.text('PLAY'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Morning Bathroom'), findsOneWidget);
    expect(find.text('Ch.2 Coast & Craft'), findsOneWidget);
    await tester.tap(find.text('Ch.2 Coast & Craft'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Job-Site Bucket'), findsOneWidget);

    await tester.tap(find.text('Ch.1 Outdoors'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Morning Bathroom'));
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

  testWidgets('Physics Lab and Settings & Stats render cleanly', (tester) async {
    await pumpLandscapeApp(tester);

    await tester.tap(find.text('Lab'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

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
    expect(find.text('STATS'), findsOneWidget);
    expect(find.text('CHAPTER ACCURACY'), findsOneWidget);
    expect(find.text('One-Thumb Auto-Flow'), findsOneWidget);
    expect(find.text('Tilt Phone to Aim'), findsOneWidget);
    expect(find.text('Virtual Thumbstick'), findsOneWidget);
    expect(find.text('Remember Last Aim'), findsOneWidget);
  });

  testWidgets('Wardrobe & Stealth / Blitz / Trick & Dual UI navigate cleanly',
      (tester) async {
    await pumpLandscapeApp(tester);

    // Home top-bar & minimal mode actions
    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Endless'), findsOneWidget);
    expect(find.text('Lab'), findsOneWidget);
    expect(find.text('2P Duel'), findsOneWidget);
    expect(find.text('Modes'), findsOneWidget);

    await tester.tap(find.text('Modes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Stealth'), findsOneWidget);
    expect(find.text('60s Blitz'), findsOneWidget);
    expect(find.text('2P Party'), findsOneWidget);
    expect(find.text('Boss Rush'), findsOneWidget);
    expect(find.text('Burst'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    // Open Supply Bag tabs (Wardrobe + Loadout Kits, Themes, Stickers)
    await tester.tap(find.byKey(const ValueKey('home_coins_pill')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Wardrobe'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('+ Save 1'), findsOneWidget);
    expect(find.text('Custom Dye • 40'), findsOneWidget);
    expect(find.text('Quack Buddy • 25'), findsOneWidget);
    await tester.tap(find.text('Stickers'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Sniper Clean'), findsOneWidget);
    await tester.tap(find.text('Scratch'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('FREE DAILY BONUS TICKET'), findsOneWidget);
    await tester.tap(find.text('Quick Scratch'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('DAILY TICKET CLAIMED'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    // Launch 2P Split Duel cleanly & confirm P1/P2 FLOW buttons render!
    await tester.tap(find.text('2P Duel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('P1 FLOW'), findsOneWidget);
    expect(find.text('P2 FLOW'), findsOneWidget);
  });
}
