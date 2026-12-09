import 'package:flutter/material.dart';

import '../../aim/aim_scheme.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';
import '../../widgets/aim_scheme_picker.dart';
import 'settings_scroll.dart';

/// Gameplay preference tiles.
class GameplaySettingsPanel extends StatelessWidget {
  const GameplaySettingsPanel({
    super.key,
    required this.progress,
    required this.onChanged,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsScrollList(
      children: [
        SettingTile.switcher(
          title: l10n.oneThumbAutoFlow,
          subtitle: l10n.oneThumbAutoFlowSubtitle,
          value: progress.autoFlowOnAim,
          onChanged: (v) => onChanged(progress.copyWith(autoFlowOnAim: v)),
        ),
        SettingTile.switcher(
          title: l10n.tapToToggleFlow,
          subtitle: l10n.tapToToggleFlowSubtitle,
          value: progress.toggleFlowMode,
          onChanged: (v) => onChanged(progress.copyWith(toggleFlowMode: v)),
        ),
        SettingTile.switcher(
          title: l10n.slideFlowPressure,
          subtitle: l10n.slideFlowPressureSubtitle,
          value: progress.pressureFlowEnabled,
          onChanged: (v) =>
              onChanged(progress.copyWith(pressureFlowEnabled: v)),
        ),
        SettingTile.switcher(
          title: l10n.trainingSightDots,
          subtitle: l10n.trainingSightDotsSubtitle,
          value: progress.showTrajectoryHint,
          onChanged: (v) =>
              onChanged(progress.copyWith(showTrajectoryHint: v)),
        ),
        SettingTile.switcher(
          title: l10n.assistMode,
          subtitle: l10n.assistModeSubtitle,
          value: progress.assistMode,
          onChanged: (v) => onChanged(progress.copyWith(assistMode: v)),
        ),
        SettingTile.switcher(
          title: l10n.rememberLastAim,
          subtitle: l10n.rememberLastAimSubtitle,
          value: progress.rememberLastAim,
          onChanged: (v) => onChanged(progress.copyWith(rememberLastAim: v)),
        ),
        SettingTile.switcher(
          title: l10n.autoAdvance,
          subtitle: l10n.autoAdvanceHint,
          value: progress.autoAdvance,
          onChanged: (v) => onChanged(progress.copyWith(autoAdvance: v)),
        ),
      ],
    );
  }
}

/// Aim / tilt control tiles.
class ControlsSettingsPanel extends StatelessWidget {
  const ControlsSettingsPanel({
    super.key,
    required this.progress,
    required this.onChanged,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsScrollList(
      children: [
        AimSchemePicker(
          value: progress.aimScheme,
          reducedMotion: progress.reducedMotion,
          onChanged: (scheme) {
            final legacy = legacyAimFlagsFor(scheme);
            onChanged(
              progress.copyWith(
                aimScheme: scheme,
                joystickAim: legacy.joystickAim,
                touchAnywhereAim: legacy.touchAnywhereAim,
              ),
            );
          },
        ),
        SettingTile.switcher(
          title: l10n.aimSnap,
          subtitle: l10n.aimSnapSubtitle,
          value: progress.aimSnap,
          onChanged: (v) => onChanged(progress.copyWith(aimSnap: v)),
        ),
        SettingTile.slider(
          title: l10n.aimSensitivity,
          subtitle: progress.aimSensitivity.toStringAsFixed(2),
          sliderMin: 0.5,
          sliderMax: 2.0,
          sliderDivisions: 15,
          sliderValue: progress.aimSensitivity,
          onSliderChanged: (v) =>
              onChanged(progress.copyWith(aimSensitivity: v)),
        ),
        SettingTile.slider(
          title: l10n.aimSmoothing,
          sliderMin: 0,
          sliderMax: 1,
          sliderDivisions: 20,
          sliderValue: progress.aimSmoothing,
          onSliderChanged: (v) =>
              onChanged(progress.copyWith(aimSmoothing: v)),
        ),
        SettingTile.switcher(
          title: l10n.tiltPhoneToAim,
          subtitle: l10n.tiltPhoneToAimSubtitle,
          value: progress.tiltToAim,
          onChanged: (v) => onChanged(progress.copyWith(tiltToAim: v)),
        ),
      ],
    );
  }
}
