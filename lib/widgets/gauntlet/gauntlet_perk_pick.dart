import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../gauntlet/gauntlet_perks.dart';
import '../../l10n/l10n_ext.dart';
import '../../ui/components/glass_card.dart';
import '../../ui/components/splash_badge.dart';
import '../../ui/components/splash_button.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Between-round perk offer: three flip-in cards + optional Risky Deal.
class GauntletPerkPick extends StatelessWidget {
  const GauntletPerkPick({
    super.key,
    required this.offer,
    required this.reducedMotion,
    required this.onPick,
    required this.onRiskyLegendary,
    required this.onRiskyDoubleCoins,
    required this.onSkip,
  });

  final List<PerkKind> offer;
  final bool reducedMotion;
  final ValueChanged<PerkKind> onPick;
  final void Function(CurseKind curse, PerkKind legendary) onRiskyLegendary;
  final ValueChanged<CurseKind> onRiskyDoubleCoins;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final legendaries =
        offer.where((p) => p.rarity == PerkRarity.legendary).toList();
    final curse = CurseKind.values[offer.isEmpty ? 0 : offer.first.hashCode % 3];

    return Material(
      color: t.ink.withValues(alpha: 0.55),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: EdgeInsets.all(t.space4),
              child: GlassCard(
                opaque: true,
                padding: EdgeInsets.all(t.space4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.gauntletPickTitle,
                      style: t.h2.copyWith(color: t.ink),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: t.space1),
                    Text(
                      l10n.gauntletPickSubtitle,
                      style: t.caption.copyWith(color: t.inkSoft),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: t.space4),
                    LayoutBuilder(
                      builder: (context, c) {
                        final wide = c.maxWidth >= 520;
                        final cards = [
                          for (var i = 0; i < offer.length; i++)
                            _PerkCard(
                              perk: offer[i],
                              onTap: () => onPick(offer[i]),
                            )
                                .animate(
                                  delay: reducedMotion
                                      ? Duration.zero
                                      : (80 * i).ms,
                                )
                                .fadeIn(duration: reducedMotion ? 0.ms : 220.ms)
                                .scale(
                                  begin: reducedMotion
                                      ? const Offset(1, 1)
                                      : const Offset(0.86, 0.86),
                                  duration: reducedMotion ? 0.ms : 360.ms,
                                  curve: Curves.easeOutBack,
                                ),
                        ];
                        if (wide) {
                          return Row(
                            children: [
                              for (var i = 0; i < cards.length; i++) ...[
                                if (i > 0) SizedBox(width: t.space3),
                                Expanded(child: cards[i]),
                              ],
                            ],
                          );
                        }
                        return Column(
                          children: [
                            for (var i = 0; i < cards.length; i++) ...[
                              if (i > 0) SizedBox(height: t.space2),
                              cards[i],
                            ],
                          ],
                        );
                      },
                    ),
                    SizedBox(height: t.space4),
                    Text(
                      l10n.gauntletRiskyTitle,
                      style: t.title.copyWith(color: t.coral),
                    ),
                    SizedBox(height: t.space1),
                    Text(
                      l10n.gauntletRiskyDesc(l10n.curseTitle(curse)),
                      style: t.caption.copyWith(color: t.inkSoft),
                    ),
                    SizedBox(height: t.space2),
                    Wrap(
                      spacing: t.space2,
                      runSpacing: t.space2,
                      children: [
                        if (legendaries.isNotEmpty)
                          SplashButton(
                            size: SplashButtonSize.s,
                            variant: SplashButtonVariant.secondary,
                            onPressed: () =>
                                onRiskyLegendary(curse, legendaries.first),
                            child: Text(l10n.gauntletRiskyLegendary),
                          ),
                        SplashButton(
                          size: SplashButtonSize.s,
                          variant: SplashButtonVariant.secondary,
                          onPressed: () => onRiskyDoubleCoins(curse),
                          child: Text(l10n.gauntletRiskyDouble),
                        ),
                        TextButton(
                          onPressed: onSkip,
                          child: Text(l10n.gauntletSkipPerk),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PerkCard extends StatelessWidget {
  const _PerkCard({required this.perk, required this.onTap});

  final PerkKind perk;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final accent = switch (perk.rarity) {
      PerkRarity.common => t.azure,
      PerkRarity.rare => t.violet,
      PerkRarity.legendary => t.goldDeep,
    };
    return GlassCard(
      onTap: onTap,
      padding: EdgeInsets.all(t.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(l10n.perkIcon(perk), color: accent, size: 22),
              const Spacer(),
              SplashBadge(label: l10n.perkRarityLabel(perk.rarity)),
            ],
          ),
          SizedBox(height: t.space2),
          Text(
            l10n.perkTitle(perk),
            style: t.title.copyWith(color: t.ink),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: t.space1),
          Text(
            l10n.perkDesc(perk),
            style: t.caption.copyWith(color: t.inkSoft, height: 1.25),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
