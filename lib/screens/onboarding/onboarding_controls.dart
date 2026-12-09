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

    final short = MediaQuery.sizeOf(context).height < 440;

    return ColoredBox(
      color: t.canvas,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(short ? t.space2 : t.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: onSkip, child: Text(l10n.skip)),
              ),
              Text(
                l10n.onboardingControlsTitle,
                style: (short ? t.title : t.h2).copyWith(color: t.ink),
              ),
              SizedBox(height: t.space1),
              Text(
                l10n.onboardingControlsBody,
                style: t.body.copyWith(
                  color: t.inkSoft,
                  fontSize: short ? 12.5 : null,
                ),
                maxLines: short ? 2 : 3,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: short ? t.space2 : t.space4),
              Expanded(
                child: GlassCard(
                  padding: EdgeInsets.all(short ? t.space2 : t.space4),
                  child: SingleChildScrollView(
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
              ),
              SizedBox(height: t.space2),
              SplashButton(
                expanded: true,
                size: short ? SplashButtonSize.m : SplashButtonSize.l,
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
