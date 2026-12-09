import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/screens/locker_screen.dart';
import 'package:splash_arcade/screens/shop_screen.dart';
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
    testWidgets('Shop has no overflow at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      var progress = PlayerProgress.initial().copyWith(coins: 200);
      await tester.pumpWidget(
        _wrap(
          ShopScreen(
            progress: progress,
            soundService: sound,
            onProgressChanged: (p) => progress = p,
          ),
          size,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Locker has no overflow at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      var progress = PlayerProgress.initial().copyWith(coins: 200);
      await tester.pumpWidget(
        _wrap(
          LockerScreen(
            progress: progress,
            soundService: sound,
            onProgressChanged: (p) => progress = p,
          ),
          size,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });
  }
}
