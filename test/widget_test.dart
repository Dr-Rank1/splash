import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_splash/main.dart';
import 'package:midnight_splash/models/game_models.dart';
import 'package:midnight_splash/services/progress_repository.dart';
import 'package:midnight_splash/services/sound_service.dart';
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
    await tester.pumpWidget(
      SplashApp(
        repository: repo,
        initialProgress: PlayerProgress.initial(),
        soundService: sound,
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('Home -> Theme switch -> Campaign -> Level 1 streams cleanly',
      (tester) async {
    await pumpLandscapeApp(tester);

    expect(find.text('SPLASH!'), findsOneWidget);
    expect(find.text('16-LEVEL CAMPAIGN'), findsOneWidget);
    expect(find.text('Zen Spa'), findsOneWidget);

    await tester.tap(find.text('Zen Spa'));
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('16-LEVEL CAMPAIGN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Morning Bathroom'), findsOneWidget);
    expect(find.text('Park Hedge Bush'), findsOneWidget);

    await tester.tap(find.text('Morning Bathroom'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('DENSITY'), findsOneWidget);
    expect(find.text('THRUST'), findsOneWidget);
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

  testWidgets('Physics Lab and Settings & Stats render with zero overflow',
      (tester) async {
    await pumpLandscapeApp(tester);

    await tester.tap(find.text('PHYSICS LAB'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('SIGHT'), findsOneWidget);
    expect(find.text('Density'), findsOneWidget);
    await tester.tap(find.text('EXIT'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('TROPHY CASE'), findsOneWidget);
    expect(find.text('One-Thumb Auto-Flow'), findsOneWidget);
  });
}
