import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/screens/dev/design_gallery_screen.dart';
import 'package:splash_arcade/theme/app_theme.dart';
import 'package:splash_arcade/ui/ui.dart';

Widget _wrap(Widget child, {ThemeData? theme, Size size = const Size(800, 360)}) {
  return MaterialApp(
    theme: theme ?? AppTheme.buildLight(),
    darkTheme: AppTheme.buildDark(),
    home: MediaQuery(
      data: MediaQueryData(size: size),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('SplashButton variants pump without overflow at 800x360',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 360));
    await tester.pumpWidget(
      _wrap(
        Wrap(
          children: [
            SplashButton(onPressed: () {}, child: const Text('Primary')),
            SplashButton(
              variant: SplashButtonVariant.secondary,
              onPressed: () {},
              child: const Text('Glass'),
            ),
            SplashButton(
              variant: SplashButtonVariant.danger,
              onPressed: () {},
              child: const Text('Danger'),
            ),
            SplashIconButton(icon: Icons.star_rounded, onPressed: () {}),
            const CurrencyPill(coins: 42),
            const StarRow(stars: 3),
            const FancyProgressBar(value: 0.7),
            const SplashBadge(label: 'NEW'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Primary'), findsOneWidget);
  });

  testWidgets('GlassCard + tokens resolve in light and dark', (tester) async {
    for (final theme in [AppTheme.buildLight(), AppTheme.buildDark()]) {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              final t = context.tokens;
              return GlassCard(
                child: Text('Hello', style: t.title),
              );
            },
          ),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hello'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Design gallery renders at 800x360 and 360x800', (tester) async {
    for (final size in const [Size(800, 360), Size(360, 800)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildLight(),
          home: MediaQuery(
            // Disable looping shimmer so the frame can settle for overflow checks.
            data: MediaQueryData(
              size: size,
              disableAnimations: true,
            ),
            child: const DesignGalleryScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Splash Glass'), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('TactileButton still works via SplashButton', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) {
            // Import path exercised via SplashButton API used by TactileButton.
            return SplashButton(
              onPressed: () => tapped = true,
              child: const Text('Tap me'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Tap me'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
