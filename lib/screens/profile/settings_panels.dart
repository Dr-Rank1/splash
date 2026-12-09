import 'package:flutter/material.dart';

import '../../iap/iap_service.dart';
import '../../live/live_services.dart';
import '../../models/game_models.dart';
import '../../services/sound_service.dart';
import 'profile_rail.dart';
import 'settings_audio_display.dart';
import 'settings_data_about.dart';
import 'settings_gameplay.dart';

/// Settings body for a selected rail category.
class SettingsCategoryPanel extends StatelessWidget {
  const SettingsCategoryPanel({
    super.key,
    required this.tab,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
    required this.onResetStats,
    this.liveServices,
  });

  final ProfileRailTab tab;
  final PlayerProgress progress;
  final SoundService soundService;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final Future<void> Function() onResetStats;
  final LiveServices? liveServices;

  void _tap(PlayerProgress next) {
    soundService.playUiTap();
    onProgressChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return switch (tab) {
      ProfileRailTab.profile => const SizedBox.shrink(),
      ProfileRailTab.gameplay => GameplaySettingsPanel(
          progress: progress,
          onChanged: _tap,
        ),
      ProfileRailTab.controls => ControlsSettingsPanel(
          progress: progress,
          onChanged: _tap,
        ),
      ProfileRailTab.audio => AudioSettingsPanel(
          progress: progress,
          onChanged: _tap,
        ),
      ProfileRailTab.display => DisplaySettingsPanel(
          progress: progress,
          onChanged: _tap,
        ),
      ProfileRailTab.accessibility => AccessibilitySettingsPanel(
          progress: progress,
          onChanged: _tap,
        ),
      ProfileRailTab.language => LanguageSettingsPanel(
          progress: progress,
          onChanged: _tap,
        ),
      ProfileRailTab.dataPrivacy => DataPrivacySettingsPanel(
          progress: progress,
          onChanged: _tap,
          onResetStats: onResetStats,
          soundService: soundService,
          liveServices: liveServices,
          onRestorePurchases: () async {
            final iap = IapService();
            await iap.init();
            final next = await iap.restore(progress);
            iap.dispose();
            onProgressChanged(next);
          },
        ),
      ProfileRailTab.about => AboutSettingsPanel(soundService: soundService),
    };
  }
}
