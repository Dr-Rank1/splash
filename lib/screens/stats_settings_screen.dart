import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../live/live_services.dart';
import '../models/game_models.dart';
import '../services/sound_service.dart';
import '../ui/ui.dart';
import 'profile/profile_rail.dart';
import 'profile/profile_stats_panel.dart';
import 'profile/settings_panels.dart';

/// Profile & Stats plus categorized Settings with a clean left rail.
class StatsSettingsScreen extends StatefulWidget {
  const StatsSettingsScreen({
    super.key,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
    required this.onResetStats,
    this.liveServices,
  });

  final PlayerProgress progress;
  final SoundService soundService;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final Future<void> Function() onResetStats;
  final LiveServices? liveServices;

  @override
  State<StatsSettingsScreen> createState() => _StatsSettingsScreenState();
}

class _StatsSettingsScreenState extends State<StatsSettingsScreen> {
  ProfileRailTab _tab = ProfileRailTab.profile;
  late PlayerProgress _progress;

  @override
  void initState() {
    super.initState();
    _progress = widget.progress;
  }

  @override
  void didUpdateWidget(covariant StatsSettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _progress = widget.progress;
    }
  }

  void _commit(PlayerProgress next) {
    widget.onProgressChanged(next);
    setState(() => _progress = next);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final wide = MediaQuery.sizeOf(context).width >= 620;

    final rail = ProfileRail(
      tab: _tab,
      horizontal: !wide,
      onSelect: (tab) => setState(() => _tab = tab),
    );

    final body = _tab == ProfileRailTab.profile
        ? ProfileStatsPanel(
            progress: _progress,
            onProgressChanged: _commit,
          )
        : SettingsCategoryPanel(
            tab: _tab,
            progress: _progress,
            soundService: widget.soundService,
            onProgressChanged: _commit,
            onResetStats: widget.onResetStats,
            liveServices: widget.liveServices,
          );

    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(t.space3),
          child: Column(
            children: [
              Row(
                children: [
                  SplashIconButton(
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  SizedBox(width: t.space2),
                  Expanded(
                    child: Text(
                      l10n.statsSettingsTitle,
                      style: t.h2.copyWith(color: t.ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: t.space3),
              Expanded(
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(width: 148, child: rail),
                          SizedBox(width: t.space3),
                          Expanded(child: body),
                        ],
                      )
                    : Column(
                        children: [
                          SizedBox(height: 52, child: rail),
                          SizedBox(height: t.space2),
                          Expanded(child: body),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
