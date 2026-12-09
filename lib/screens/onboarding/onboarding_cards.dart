import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../ui/ui.dart';

/// Three illustrated swipe cards: Aim, Flow, Score.
class OnboardingCardsPhase extends StatefulWidget {
  const OnboardingCardsPhase({
    super.key,
    required this.onContinue,
    required this.onSkipAll,
  });

  final VoidCallback onContinue;
  final VoidCallback onSkipAll;

  @override
  State<OnboardingCardsPhase> createState() => _OnboardingCardsPhaseState();
}

class _OnboardingCardsPhaseState extends State<OnboardingCardsPhase> {
  final _page = PageController();
  int _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final cards = [
      (Icons.touch_app_rounded, t.azure, l10n.onboardingCardAimTitle,
          l10n.onboardingCardAimBody),
      (Icons.water_drop_rounded, t.mint, l10n.onboardingCardFlowTitle,
          l10n.onboardingCardFlowBody),
      (Icons.star_rounded, t.gold, l10n.onboardingCardScoreTitle,
          l10n.onboardingCardScoreBody),
    ];
    final last = _index >= cards.length - 1;

    return ColoredBox(
      color: t.canvas,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(t.space4),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: widget.onSkipAll,
                  child: Text(l10n.skip),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _page,
                  itemCount: cards.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final c = cards[i];
                    return GlassCard(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(c.$1, size: 64, color: c.$2),
                          SizedBox(height: t.space4),
                          Text(
                            c.$3,
                            style: t.h2.copyWith(color: t.ink),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: t.space2),
                          Text(
                            c.$4,
                            style: t.body.copyWith(color: t.inkSoft),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: t.space3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < cards.length; i++)
                    Container(
                      width: i == _index ? 18 : 8,
                      height: 8,
                      margin: EdgeInsets.symmetric(horizontal: t.space1),
                      decoration: BoxDecoration(
                        color: i == _index ? t.azure : t.glassBorder,
                        borderRadius: BorderRadius.circular(t.radiusPill),
                      ),
                    ),
                ],
              ),
              SizedBox(height: t.space3),
              SplashButton(
                expanded: true,
                onPressed: () {
                  if (last) {
                    widget.onContinue();
                  } else {
                    _page.nextPage(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                    );
                  }
                },
                child: Text(last ? l10n.onboardingStart : l10n.onboardingNext),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
