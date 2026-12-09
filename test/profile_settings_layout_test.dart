import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/screens/stats_settings_screen.dart';
import 'package:splash_arcade/services/sound_service.dart';
import 'package:splash_arcade/theme/app_theme.dart';

Widget _wrap(Widget child, Size size) {
  return MaterialApp(
    theme: AppTheme.buildLight(),
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(size: size, disableAnimations: true),
      child: child,
    ),
  );
}

void main() {
  late SoundService sound;

  setUp(() {
    sound = SoundService(testMode: true);
  });

  for (final size in const [Size(800, 360), Size(360, 800)]) {
    testWidgets('Profile & Settings has no overflow at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      var progress = PlayerProgress.initial().copyWith(
        displayName: 'Tester',
        totalPlaySeconds: 4000,
        joinedAtMs: 1700000000000,
        dailyHistory: const ['2026-3-1', '2026-3-2'],
        hitsByTarget: {'toilet': 60},
        reducedMotion: true,
      );
      await tester.pumpWidget(
        _wrap(
          StatsSettingsScreen(
            progress: progress,
            soundService: sound,
            onProgressChanged: (p) => progress = p,
            onResetStats: () async {},
          ),
          size,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);

      // Walk a couple of settings rails.
      final gameplay = find.text('Gameplay');
      if (gameplay.evaluate().isNotEmpty) {
        await tester.tap(gameplay.first);
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
      final display = find.text('Display');
      if (display.evaluate().isNotEmpty) {
        await tester.tap(display.first);
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
