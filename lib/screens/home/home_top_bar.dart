import 'package:flutter/material.dart';

import '../../data/levels.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/components/currency_pill.dart';
import '../../ui/components/splash_icon_button.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Safe-area top strip: player chip, currency, shop, settings, daily chest.
class HomeTopBar extends StatelessWidget {
  const HomeTopBar({
    super.key,
    required this.progress,
    required this.onOpenShop,
    required this.onOpenLocker,
    required this.onOpenSettings,
    required this.onOpenDailyChest,
  });

  final PlayerProgress progress;
  final VoidCallback onOpenShop;
  final VoidCallback onOpenLocker;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenDailyChest;

  bool get _chestClaimable {
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    return progress.dailyScratchDate != today;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final level = progress.highestUnlockedLevel.clamp(
      1,
      LevelCatalog.allCampaignAndPuzzles.length,
    );
    final chapterIndex = ((level - 1) ~/ 6).clamp(0, 5);
    final chapter = l10n.chapterTitle(chapterIndex);

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 520;
        return Row(
          children: [
            Flexible(
              child: _PlayerChip(
                hat: progress.equippedHat,
                starsLabel: l10n.playerStars(
                  progress.totalStars,
                  LevelCatalog.maxStars,
                ),
                chapter: chapter,
                compact: narrow,
              ),
            ),
            SizedBox(width: t.space1),
            KeyedSubtree(
              key: const ValueKey('home_coins_pill'),
              child: Semantics(
                button: true,
                label: l10n.coinsCount(progress.coins),
                child: CurrencyPill(
                  coins: progress.coins,
                  onTap: onOpenShop,
                ),
              ),
            ),
            if (!narrow) ...[
              SplashIconButton(
                icon: Icons.shopping_bag_rounded,
                tooltip: l10n.shop,
                onPressed: onOpenShop,
              ),
              SplashIconButton(
                icon: Icons.checkroom_rounded,
                tooltip: l10n.lockerTitle,
                onPressed: onOpenLocker,
              ),
            ],
            SplashIconButton(
              icon: Icons.settings_rounded,
              tooltip: l10n.settings,
              onPressed: onOpenSettings,
            ),
            _DailyChestButton(
              claimable: _chestClaimable,
              label: l10n.dailyChest,
              onPressed: onOpenDailyChest,
            ),
          ],
        );
      },
    );
  }
}

class _PlayerChip extends StatelessWidget {
  const _PlayerChip({
    required this.hat,
    required this.starsLabel,
    required this.chapter,
    this.compact = false,
  });

  final CharacterHat hat;
  final String starsLabel;
  final String chapter;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: '$chapter, $starsLabel',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: t.space2,
          vertical: t.space1 + 2,
        ),
        decoration: BoxDecoration(
          color: t.glass,
          borderRadius: BorderRadius.circular(t.radiusPill),
          border: Border.all(color: t.glassBorder),
          boxShadow: t.shadowColored(t.azureDeep.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: compact ? 14 : 16,
              backgroundColor: t.azure.withValues(alpha: 0.18),
              child: Icon(
                _hatIcon(hat),
                size: compact ? 16 : 18,
                color: t.azureDeep,
              ),
            ),
            SizedBox(width: t.space2),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: 14, color: t.gold),
                      SizedBox(width: t.space1),
                      Flexible(
                        child: Text(
                          starsLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.caption.copyWith(
                            color: t.ink,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!compact)
                    Text(
                      chapter,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.caption.copyWith(color: t.inkSoft, fontSize: 11),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _hatIcon(CharacterHat hat) => switch (hat) {
        CharacterHat.propellerCap => Icons.toys_rounded,
        CharacterHat.duckFloat => Icons.emoji_nature_rounded,
        CharacterHat.wizardHat => Icons.star_rounded,
        CharacterHat.diverHelmet => Icons.sailing_rounded,
        CharacterHat.crown => Icons.workspace_premium_rounded,
        CharacterHat.cowboyHat => Icons.south_america_rounded,
        CharacterHat.partyCone => Icons.celebration_rounded,
        CharacterHat.snorkelMask => Icons.water_rounded,
        CharacterHat.flowerCrown => Icons.local_florist_rounded,
        CharacterHat.stageDefault => Icons.face_rounded,
      };
}

class _DailyChestButton extends StatelessWidget {
  const _DailyChestButton({
    required this.claimable,
    required this.label,
    required this.onPressed,
  });

  final bool claimable;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: IconButton(
        tooltip: label,
        onPressed: onPressed,
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              Icons.inventory_2_rounded,
              color: claimable ? t.goldDeep : t.inkSoft,
            ),
            if (claimable)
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
    );
  }
}
