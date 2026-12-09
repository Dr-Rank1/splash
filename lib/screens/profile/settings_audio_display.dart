import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../services/notification_scheduler.dart';
import '../../ui/ui.dart';
import 'settings_scroll.dart';

/// Audio volume + haptics tiles.
class AudioSettingsPanel extends StatelessWidget {
  const AudioSettingsPanel({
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
          title: l10n.soundEffects,
          subtitle: l10n.soundEffectsSubtitle,
          value: progress.sfxEnabled,
          onChanged: (v) => onChanged(progress.copyWith(sfxEnabled: v)),
        ),
        SettingTile.slider(
          title: l10n.volumeMaster,
          subtitle: l10n.volumeMasterHint,
          sliderValue: progress.masterVolume,
          onSliderChanged: (v) =>
              onChanged(progress.copyWith(masterVolume: v)),
        ),
        SettingTile.slider(
          title: l10n.volumeMusic,
          subtitle: l10n.volumeMusicHint,
          sliderValue: progress.musicVolume,
          onSliderChanged: (v) =>
              onChanged(progress.copyWith(musicVolume: v)),
        ),
        SettingTile.slider(
          title: l10n.volumeSfx,
          subtitle: l10n.volumeSfxHint,
          sliderValue: progress.sfxVolume,
          onSliderChanged: (v) => onChanged(progress.copyWith(sfxVolume: v)),
        ),
        SettingTile.slider(
          title: l10n.volumeAmbience,
          subtitle: l10n.volumeAmbienceHint,
          sliderValue: progress.ambienceVolume,
          onSliderChanged: (v) =>
              onChanged(progress.copyWith(ambienceVolume: v)),
        ),
        SettingTile.choice(
          title: l10n.hapticIntensityTitle,
          choices: [
            l10n.hapticOff,
            l10n.hapticLow,
            l10n.hapticNormal,
            l10n.hapticStrong,
          ],
          choiceIndex: progress.hapticIntensity.index,
          onChoiceChanged: (i) {
            final h = HapticIntensity.values[i];
            onChanged(
              progress.copyWith(
                hapticIntensity: h,
                hapticsEnabled: h.enabled,
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Display / theme / orientation tiles.
class DisplaySettingsPanel extends StatelessWidget {
  const DisplaySettingsPanel({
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
        SettingTile.choice(
          title: l10n.appTheme,
          choices: AppUiThemeMode.values
              .map((m) => context.l10n.uiThemeLabel(m))
              .toList(),
          choiceIndex: progress.uiThemeMode.index,
          onChoiceChanged: (i) => onChanged(
            progress.copyWith(uiThemeMode: AppUiThemeMode.values[i]),
          ),
        ),
        SettingTile.choice(
          title: l10n.graphicsQuality,
          choices: GraphicsQuality.values
              .map((q) => l10n.graphicsLabel(q))
              .toList(),
          choiceIndex: progress.graphicsQuality.index,
          onChoiceChanged: (i) => onChanged(
            progress.copyWith(graphicsQuality: GraphicsQuality.values[i]),
          ),
        ),
        SettingTile.slider(
          title: l10n.hudScale,
          subtitle: l10n.hudScaleSubtitle,
          sliderMin: 0.8,
          sliderMax: 1.3,
          sliderDivisions: 10,
          sliderValue: progress.hudScale,
          onSliderChanged: (v) => onChanged(progress.copyWith(hudScale: v)),
        ),
        SettingTile.switcher(
          title: l10n.leftHandedHud,
          subtitle: l10n.leftHandedHudSubtitle,
          value: progress.leftHanded,
          onChanged: (v) => onChanged(progress.copyWith(leftHanded: v)),
        ),
        SettingTile.switcher(
          title: l10n.realClockSky,
          subtitle: l10n.realClockSkySubtitle,
          value: progress.realClockSky,
          onChanged: (v) => onChanged(progress.copyWith(realClockSky: v)),
        ),
        SettingTile.switcher(
          title: l10n.allowPortrait,
          subtitle: l10n.allowPortraitSubtitle,
          value: progress.allowPortrait,
          onChanged: (v) => onChanged(progress.copyWith(allowPortrait: v)),
        ),
        SettingTile.switcher(
          title: l10n.reducedMotion,
          subtitle: l10n.reducedMotionSubtitle,
          value: progress.reducedMotion,
          onChanged: (v) => onChanged(progress.copyWith(reducedMotion: v)),
        ),
        SettingTile.switcher(
          title: l10n.metaNotifEnable,
          subtitle: l10n.metaNotifEnableHint,
          value: progress.notificationsEnabled,
          onChanged: (v) async {
            var next = progress.copyWith(notificationsEnabled: v);
            if (v) {
              final ok =
                  await NotificationScheduler.instance.requestPermissionIfNeeded();
              if (!ok) {
                if (context.mounted) {
                  SplashToast.show(
                    context,
                    title: l10n.metaNotifPermissionDenied,
                  );
                }
                next = next.copyWith(notificationsEnabled: false);
              }
            }
            onChanged(next);
            await NotificationScheduler.instance.syncFromProgress(
              next,
              dailyTitle: l10n.metaNotifTitle,
              dailyBody: l10n.metaNotifBody,
              streakTitle: l10n.metaNotifStreakTitle,
              streakBody: l10n.metaNotifStreakBody,
            );
          },
        ),
        SettingTile.action(
          title: l10n.metaNotifTime,
          subtitle:
              '${progress.notificationHour.toString().padLeft(2, '0')}:${progress.notificationMinute.toString().padLeft(2, '0')}',
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(
                hour: progress.notificationHour,
                minute: progress.notificationMinute,
              ),
            );
            if (picked == null) return;
            final next = progress.copyWith(
              notificationHour: picked.hour,
              notificationMinute: picked.minute,
            );
            onChanged(next);
            await NotificationScheduler.instance.syncFromProgress(
              next,
              dailyTitle: l10n.metaNotifTitle,
              dailyBody: l10n.metaNotifBody,
              streakTitle: l10n.metaNotifStreakTitle,
              streakBody: l10n.metaNotifStreakBody,
            );
          },
        ),
      ],
    );
  }
}

/// Color mode / contrast tiles.
class AccessibilitySettingsPanel extends StatelessWidget {
  const AccessibilitySettingsPanel({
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
        SettingTile.choice(
          title: l10n.colorModeTitle,
          choices: [
            l10n.colorModeNormal,
            l10n.colorModeDeuteranopia,
            l10n.colorModeProtanopia,
            l10n.colorModeTritanopia,
          ],
          choiceIndex: progress.colorMode.index,
          onChoiceChanged: (i) => onChanged(
            progress.copyWith(colorMode: ColorMode.values[i]),
          ),
        ),
        SettingTile.switcher(
          title: l10n.highContrastHud,
          subtitle: l10n.highContrastHudSubtitle,
          value: progress.highContrastHud,
          onChanged: (v) => onChanged(progress.copyWith(highContrastHud: v)),
        ),
      ],
    );
  }
}

/// Locale selection tiles.
class LanguageSettingsPanel extends StatelessWidget {
  const LanguageSettingsPanel({
    super.key,
    required this.progress,
    required this.onChanged,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final codes = <String?>[null, 'en', 'sw'];
    final labels = [
      l10n.languageSystem,
      l10n.languageEnglish,
      l10n.languageKiswahili,
    ];
    final idx = codes.indexOf(progress.localeCode).clamp(0, 2);
    return SettingsScrollList(
      children: [
        SettingTile.choice(
          title: l10n.language,
          choices: labels,
          choiceIndex: idx,
          onChoiceChanged: (i) =>
              onChanged(progress.copyWith(localeCode: codes[i])),
        ),
      ],
    );
  }
}
