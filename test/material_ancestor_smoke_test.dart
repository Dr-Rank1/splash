import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/aim/aim_scheme.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';
import 'package:splash_arcade/theme/app_theme.dart';
import 'package:splash_arcade/ui/ui.dart';
import 'package:splash_arcade/widgets/aim_scheme_picker.dart';

/// Pumps [child] under MaterialApp *without* a Scaffold — the failure mode
/// that produced "No Material widget found" for ChoiceChip on onboarding.
Widget _wrapNoScaffold(Widget child) {
  return MaterialApp(
    theme: AppTheme.buildLight(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: ColoredBox(
      color: const Color(0xFF0B1E33),
      child: child,
    ),
  );
}

void main() {
  testWidgets('AimSchemePicker ChoiceChips work without Scaffold',
      (tester) async {
    await tester.pumpWidget(
      _wrapNoScaffold(
        AimSchemePicker(
          value: AimScheme.slingshot,
          reducedMotion: true,
          onChanged: (_) {},
          schemes: const [
            AimScheme.slingshot,
            AimScheme.knob,
            AimScheme.tapToAim,
          ],
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(ChoiceChip), findsWidgets);
  });

  testWidgets('SettingTile.choice ChoiceChips work without Scaffold',
      (tester) async {
    await tester.pumpWidget(
      _wrapNoScaffold(
        SettingTile.choice(
          title: 'Quality',
          choices: const ['Low', 'Med', 'High'],
          choiceIndex: 1,
          onChoiceChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(ChoiceChip), findsNWidgets(3));
  });

  testWidgets('GlassCard hosts Switch without Material error', (tester) async {
    await tester.pumpWidget(
      _wrapNoScaffold(
        GlassCard(
          child: SettingTile.switcher(
            title: 'Reduced motion',
            value: true,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Switch), findsOneWidget);
  });
}
