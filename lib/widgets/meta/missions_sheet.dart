import 'package:flutter/material.dart';

import '../../data/economy_config.dart';
import '../../l10n/l10n_ext.dart';
import '../../meta/meta_progress.dart';
import '../../meta/mission_models.dart';
import '../../models/game_models.dart';
import '../../services/ad_service.dart';
import '../../services/sound_service.dart';
import '../../ui/ui.dart';

Future<void> showMissionsSheet({
  required BuildContext context,
  required PlayerProgress progress,
  required ValueChanged<PlayerProgress> onProgressChanged,
  required SoundService soundService,
  AdService? adService,
}) {
  return showSplashBottomSheet<void>(
    context: context,
    builder: (ctx) => MissionsSheet(
      progress: progress,
      onProgressChanged: onProgressChanged,
      soundService: soundService,
      adService: adService,
    ),
  );
}

/// Daily + weekly mission list with claim and one reroll/day.
class MissionsSheet extends StatefulWidget {
  const MissionsSheet({
    super.key,
    required this.progress,
    required this.onProgressChanged,
    required this.soundService,
    this.adService,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final SoundService soundService;
  final AdService? adService;

  @override
  State<MissionsSheet> createState() => _MissionsSheetState();
}

class _MissionsSheetState extends State<MissionsSheet> {
  late PlayerProgress _progress;

  @override
  void initState() {
    super.initState();
    _progress = MetaProgress.ensureFresh(widget.progress);
    if (!identical(_progress, widget.progress) &&
        (_progress.missionsDayKey != widget.progress.missionsDayKey ||
            _progress.missionsWeekKey != widget.progress.missionsWeekKey)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onProgressChanged(_progress);
      });
    }
  }

  void _set(PlayerProgress next) {
    setState(() => _progress = next);
    widget.onProgressChanged(next);
  }

  Future<void> _reroll(int slot) async {
    final l10n = context.l10n;
    final canCoins =
        _progress.coins >= EconomyConfig.missionRerollCoinCost;
    final useAd = widget.adService != null && !canCoins;
    if (!canCoins && !useAd) {
      SplashToast.show(context, title: l10n.metaRerollNeedCoins);
      return;
    }
    if (useAd) {
      final ok = await widget.adService!.showRewardedAd();
      if (!ok || !mounted) return;
    }
    final next = MetaProgress.rerollDailyMission(
      _progress,
      slot: slot,
      paidWithCoins: !useAd,
    );
    if (next == null) {
      SplashToast.show(context, title: l10n.metaRerollUsed);
      return;
    }
    widget.soundService.playUiTap();
    _set(next);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final daily = MetaProgress.dailyOf(_progress);
    final weekly = MetaProgress.weeklyOf(_progress);
    final rerollUsed = _progress.missionRerollDayKey != null &&
        _progress.missionRerollDayKey == _progress.missionsDayKey;

    return Padding(
      padding: EdgeInsets.fromLTRB(t.space4, t.space2, t.space4, t.space4),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.metaMissionsTitle, style: t.h2.copyWith(color: t.ink)),
            SizedBox(height: t.space1),
            Text(l10n.metaMissionsSubtitle,
                style: t.caption.copyWith(color: t.inkSoft)),
            SizedBox(height: t.space3),
            Expanded(
              child: ListView(
                children: [
                  Text(l10n.metaDailyMissions,
                      style: t.label.copyWith(color: t.azureDeep)),
                  SizedBox(height: t.space2),
                  for (var i = 0; i < daily.length; i++)
                    _MissionTile(
                      mission: daily[i],
                      onClaim: () {
                        widget.soundService.playUiTap();
                        _set(MetaProgress.claimMission(_progress, daily[i].id));
                      },
                      onReroll: rerollUsed || daily[i].claimed
                          ? null
                          : () => _reroll(i),
                    ),
                  SizedBox(height: t.space3),
                  Text(l10n.metaWeeklyMissions,
                      style: t.label.copyWith(color: t.azureDeep)),
                  SizedBox(height: t.space2),
                  for (final m in weekly)
                    _MissionTile(
                      mission: m,
                      onClaim: () {
                        widget.soundService.playUiTap();
                        _set(MetaProgress.claimMission(_progress, m.id));
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissionTile extends StatelessWidget {
  const _MissionTile({
    required this.mission,
    required this.onClaim,
    this.onReroll,
  });

  final MissionInstance mission;
  final VoidCallback onClaim;
  final VoidCallback? onReroll;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: t.space2),
      child: GlassCard(
        opaque: true,
        padding: EdgeInsets.all(t.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.metaMissionDesc(mission.kind.name, mission.target),
                    style: t.body.copyWith(color: t.ink),
                  ),
                ),
                Text(
                  '+${mission.rewardCoins}',
                  style: t.caption.copyWith(
                    color: t.goldDeep,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            SizedBox(height: t.space2),
            FancyProgressBar(value: mission.fraction, height: 10),
            SizedBox(height: t.space1),
            Row(
              children: [
                Text(
                  '${mission.progress.clamp(0, mission.target)}/${mission.target}',
                  style: t.caption.copyWith(color: t.inkSoft),
                ),
                const Spacer(),
                if (onReroll != null)
                  TextButton(
                    onPressed: onReroll,
                    child: Text(l10n.metaReroll),
                  ),
                if (mission.claimable)
                  SplashButton(
                    size: SplashButtonSize.s,
                    onPressed: onClaim,
                    child: Text(l10n.metaClaim),
                  )
                else if (mission.claimed)
                  SplashBadge(label: l10n.metaClaimed),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
