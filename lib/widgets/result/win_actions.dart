import 'package:flutter/material.dart';

import '../../challenge/challenge_codec.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';
import 'bonus_wheel_prize.dart';
import 'replay_section.dart';
import 'share_card.dart';

/// Post-ceremony actions: share, bonus spin, 2× coins, navigation.
class WinActionBar extends StatelessWidget {
  const WinActionBar({
    super.key,
    required this.result,
    required this.hasNextLevel,
    required this.shareKey,
    required this.wheelClaimed,
    required this.doubleClaimed,
    required this.freeSpin,
    required this.onRetry,
    required this.onNext,
    required this.onMenu,
    required this.onBonusSpin,
    required this.onDoubleCoins,
    this.onClaimBonusWheelPrize,
    this.onDoubleCoinsAd,
    this.challengeInviteBuilder,
  });

  final LevelResult result;
  final bool hasNextLevel;
  final GlobalKey shareKey;
  final bool wheelClaimed;
  final bool doubleClaimed;
  final bool freeSpin;
  final VoidCallback onRetry;
  final VoidCallback onNext;
  final VoidCallback onMenu;
  final VoidCallback onBonusSpin;
  final VoidCallback onDoubleCoins;
  final ValueChanged<BonusWheelPrize>? onClaimBonusWheelPrize;
  final Future<bool> Function()? onDoubleCoinsAd;

  /// When non-null, shows Challenge — builds the invite to share.
  final ChallengeInvite Function()? challengeInviteBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ReplaySection(frames: result.replayFrames),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          children: [
            TextButton.icon(
              onPressed: () => shareResultCard(
                context: context,
                boundaryKey: shareKey,
                result: result,
              ),
              icon: Icon(Icons.ios_share_rounded, size: 16, color: t.azure),
              label: Text(l10n.share, style: t.label),
            ),
            if (challengeInviteBuilder != null)
              TextButton.icon(
                key: const ValueKey('challenge_friend_btn'),
                onPressed: () {
                  final invite = challengeInviteBuilder!();
                  shareChallengeCard(
                    context: context,
                    boundaryKey: shareKey,
                    result: result,
                    invite: invite,
                  );
                },
                icon: Icon(Icons.groups_rounded, size: 16, color: t.mint),
                label: Text(l10n.challengeShort, style: t.label),
              ),
            if (!wheelClaimed && onClaimBonusWheelPrize != null)
              TextButton.icon(
                onPressed: onBonusSpin,
                icon: Icon(
                  freeSpin
                      ? Icons.casino_rounded
                      : Icons.ondemand_video_rounded,
                  size: 16,
                  color: t.goldDeep,
                ),
                label: Text(
                  l10n.bonusSpin,
                  style: t.label.copyWith(color: t.goldDeep),
                ),
              ),
          ],
        ),
        if (!doubleClaimed && onDoubleCoinsAd != null) ...[
          SizedBox(height: t.space2),
          SplashButton(
            onPressed: onDoubleCoins,
            variant: SplashButtonVariant.secondary,
            icon: Icons.ondemand_video_rounded,
            expanded: true,
            child: Text(l10n.doubleCoinsAd(result.coinsEarned * 2)),
          ),
        ],
        SizedBox(height: t.space3),
        Row(
          children: [
            Expanded(
              child: SplashButton(
                onPressed: onMenu,
                variant: SplashButtonVariant.secondary,
                child: Text(l10n.home),
              ),
            ),
            SizedBox(width: t.space2),
            Expanded(
              child: SplashButton(
                onPressed: onRetry,
                variant: SplashButtonVariant.secondary,
                child: Text(l10n.retryNow),
              ),
            ),
            if (hasNextLevel) ...[
              SizedBox(width: t.space2),
              Expanded(
                flex: 2,
                child: SplashButton(
                  onPressed: onNext,
                  variant: SplashButtonVariant.primary,
                  child: Text(l10n.nextLevel),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
