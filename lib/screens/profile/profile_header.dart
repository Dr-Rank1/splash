import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/levels.dart';
import '../../l10n/l10n_ext.dart';
import '../../meta/xp_curve.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';
import '../../widgets/meta/level_ring.dart';
import '../shop/cosmetic_preview.dart';

/// Character preview, editable name, stars ring, flushes, play time, join date.
class ProfileHeader extends StatefulWidget {
  const ProfileHeader({
    super.key,
    required this.progress,
    required this.onProgressChanged,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onProgressChanged;

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.progress.displayName);
  }

  @override
  void didUpdateWidget(covariant ProfileHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress.displayName != widget.progress.displayName &&
        _name.text != widget.progress.displayName) {
      _name.text = widget.progress.displayName;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _commitName() {
    final name = PlayerProgress.sanitizeDisplayName(_name.text);
    _name.text = name;
    if (name != widget.progress.displayName) {
      widget.onProgressChanged(widget.progress.copyWith(displayName: name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final progress = widget.progress;
    final playH = progress.totalPlaySeconds ~/ 3600;
    final playM = (progress.totalPlaySeconds % 3600) ~/ 60;
    final joined = progress.joinedAtMs == null
        ? '—'
        : _formatDate(
            DateTime.fromMillisecondsSinceEpoch(progress.joinedAtMs!),
          );
    final maxStars = LevelCatalog.maxStars;
    final starFrac =
        maxStars == 0 ? 0.0 : (progress.totalStars / maxStars).clamp(0.0, 1.0);

    return GlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            height: 120,
            child: CosmeticPreview(
              progress: progress,
              offer: null,
              reducedMotion: progress.reducedMotion,
            ),
          ),
          SizedBox(width: t.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _name,
                  style: t.title.copyWith(color: t.ink),
                  maxLength: PlayerProgress.displayNameMaxLen,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(
                      PlayerProgress.displayNameMaxLen,
                    ),
                  ],
                  decoration: InputDecoration(
                    isDense: true,
                    counterText: '',
                    hintText: l10n.profileDisplayNameHint,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onEditingComplete: _commitName,
                  onTapOutside: (_) {
                    _commitName();
                    FocusScope.of(context).unfocus();
                  },
                ),
                SizedBox(height: t.space2),
                Row(
                  children: [
                    LevelRing(playerXp: progress.playerXp, size: 48),
                    SizedBox(width: t.space2),
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: starFrac,
                            strokeWidth: 4,
                            backgroundColor: t.glassBorder,
                            color: t.gold,
                          ),
                          Text(
                            '${progress.totalStars}',
                            style: t.caption.copyWith(
                              color: t.ink,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: t.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.metaLevelLabel(
                              XpCurve.levelFromXp(progress.playerXp),
                            ),
                            style: t.label.copyWith(color: t.azureDeep),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${l10n.statFlushes}: ${progress.totalFlushes}',
                            style: t.caption.copyWith(color: t.inkSoft),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${l10n.profilePlayTime}: ${l10n.profilePlayTimeValue(playH, playM)}',
                            style: t.caption.copyWith(color: t.inkSoft),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${l10n.profileJoined}: $joined',
                            style: t.caption.copyWith(color: t.inkSoft),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
