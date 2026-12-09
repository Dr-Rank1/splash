import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';

/// Accessibility quick picks: reduced motion, larger HUD, haptics.
class OnboardingAccessibilityPhase extends StatelessWidget {
  const OnboardingAccessibilityPhase({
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

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final largerHud = progress.hudScale >= 1.12;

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
                l10n.onboardingA11yTitle,
                style: (short ? t.title : t.h2).copyWith(color: t.ink),
              ),
              SizedBox(height: t.space1),
              Text(
                l10n.onboardingA11yBody,
                style: t.body.copyWith(
                  color: t.inkSoft,
                  fontSize: short ? 12.5 : null,
                ),
                maxLines: short ? 2 : 3,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: short ? t.space2 : t.space4),
              Expanded(
                child: ListView(
                  children: [
                    GlassCard(
                      padding: EdgeInsets.all(short ? t.space2 : t.space4),
                      child: Column(
                        children: [
                          SettingTile.switcher(
                            title: l10n.reducedMotion,
                            subtitle: l10n.reducedMotionSubtitle,
                            value: progress.reducedMotion,
                            onChanged: (v) =>
                                onChanged(progress.copyWith(reducedMotion: v)),
                          ),
                          SettingTile.switcher(
                            title: l10n.onboardingA11yLargerHud,
                            subtitle: l10n.onboardingA11yLargerHudHint,
                            value: largerHud,
                            onChanged: (v) => onChanged(
                              progress.copyWith(hudScale: v ? 1.15 : 1.0),
                            ),
                          ),
                          SettingTile.switcher(
                            title: l10n.onboardingA11yHaptics,
                            subtitle: l10n.onboardingA11yHapticsHint,
                            value: progress.hapticIntensity.enabled,
                            onChanged: (v) => onChanged(
                              progress.copyWith(
                                hapticIntensity: v
                                    ? HapticIntensity.normal
                                    : HapticIntensity.off,
                                hapticsEnabled: v,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
