import 'package:flutter/material.dart';

import '../../aim/aim_scheme.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';
import '../../widgets/aim_scheme_picker.dart';

/// Control-scheme picker limited to Slingshot / Knob / Tap with live preview.
class OnboardingControlsPhase extends StatelessWidget {
  const OnboardingControlsPhase({
    super.key,
    required this.progress,
    required this.onChanged,
    required this.onContinue,
    required this.onSkip,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onChanged;
  final VoidCallback onContinue;
  final VoidCallback onSkip;

  static const _choices = [
    AimScheme.slingshot,
    AimScheme.knob,
    AimScheme.tapToAim,
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final scheme = _choices.contains(progress.aimScheme)
        ? progress.aimScheme
        : AimScheme.slingshot;

    return ColoredBox(
      color: t.canvas,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(t.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: onSkip, child: Text(l10n.skip)),
              ),
              Text(l10n.onboardingControlsTitle, style: t.h2.copyWith(color: t.ink)),
              SizedBox(height: t.space2),
              Text(
                l10n.onboardingControlsBody,
                style: t.body.copyWith(color: t.inkSoft),
              ),
              SizedBox(height: t.space4),
              Expanded(
                child: GlassCard(
                  child: AimSchemePicker(
                    value: scheme,
                    schemes: _choices,
                    reducedMotion: progress.reducedMotion,
                    onChanged: (s) {
                      final legacy = legacyAimFlagsFor(s);
                      onChanged(
                        progress.copyWith(
                          aimScheme: s,
                          joystickAim: legacy.joystickAim,
                          touchAnywhereAim: legacy.touchAnywhereAim,
                        ),
                      );
                    },
                  ),
                ),
              ),
              SizedBox(height: t.space3),
              SplashButton(
                expanded: true,
                onPressed: onContinue,
                child: Text(l10n.onboardingContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
