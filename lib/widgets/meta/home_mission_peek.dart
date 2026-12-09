import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../meta/meta_progress.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';

/// Compact mission progress strip for Home.
class HomeMissionPeek extends StatelessWidget {
  const HomeMissionPeek({
    super.key,
    required this.progress,
    required this.onOpenMissions,
    required this.onOpenLogin,
  });

  final PlayerProgress progress;
  final VoidCallback onOpenMissions;
  final VoidCallback onOpenLogin;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final fresh = MetaProgress.ensureFresh(progress);
    final peek = MetaProgress.peekMission(fresh);
    final claims = MetaProgress.claimableCount(fresh);
    final loginDot = MetaProgress.loginClaimable(fresh);

    return Row(
      children: [
        Expanded(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(t.radiusMd),
              onTap: onOpenMissions,
              child: Ink(
                padding: EdgeInsets.symmetric(
                  horizontal: t.space3,
                  vertical: t.space2,
                ),
                decoration: BoxDecoration(
                  color: t.glass,
                  borderRadius: BorderRadius.circular(t.radiusMd),
                  border: Border.all(color: t.glassBorder),
                ),
                child: Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(Icons.flag_rounded, color: t.azureDeep, size: 22),
                        if (claims > 0)
                          Positioned(
                            right: -3,
                            top: -3,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: t.coral,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: t.surface,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(width: t.space2),
                    Expanded(
                      child: peek == null
                          ? Text(
                              l10n.metaMissionsTitle,
                              style: t.caption.copyWith(color: t.ink),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.metaMissionDesc(
                                    peek.kind.name,
                                    peek.target,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.caption.copyWith(color: t.ink),
                                ),
                                SizedBox(height: 4),
                                FancyProgressBar(
                                  value: peek.fraction,
                                  height: 8,
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: t.space2),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(t.radiusMd),
            onTap: onOpenLogin,
            child: Ink(
              padding: EdgeInsets.all(t.space2),
              decoration: BoxDecoration(
                color: t.glass,
                borderRadius: BorderRadius.circular(t.radiusMd),
                border: Border.all(color: t.glassBorder),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    color: loginDot ? t.goldDeep : t.inkSoft,
                  ),
                  if (loginDot)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: t.coral,
                          shape: BoxShape.circle,
                          border: Border.all(color: t.surface, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
