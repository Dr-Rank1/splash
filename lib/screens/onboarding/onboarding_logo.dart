import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../l10n/l10n_ext.dart';
import '../../ui/ui.dart';

/// Brief animated Splash! logo beat before intro cards.
class OnboardingLogoPhase extends StatefulWidget {
  const OnboardingLogoPhase({
    super.key,
    required this.reducedMotion,
    required this.onDone,
  });

  final bool reducedMotion;
  final VoidCallback onDone;

  @override
  State<OnboardingLogoPhase> createState() => _OnboardingLogoPhaseState();
}

class _OnboardingLogoPhaseState extends State<OnboardingLogoPhase> {
  @override
  void initState() {
    super.initState();
    final ms = widget.reducedMotion ? 400 : 1400;
    Future<void>.delayed(Duration(milliseconds: ms), () {
      if (mounted) widget.onDone();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    Widget brand = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.versionLabel('').trim(),
          style: t.h2.copyWith(
            color: t.azure,
            fontSize: 48,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        SizedBox(height: t.space2),
        Text(
          l10n.onboardingLogoTagline,
          style: t.body.copyWith(color: t.inkSoft),
        ),
      ],
    );

    if (!widget.reducedMotion) {
      brand = brand
          .animate()
          .fadeIn(duration: 500.ms)
          .scale(
            begin: const Offset(0.86, 0.86),
            end: const Offset(1, 1),
            curve: Curves.easeOutBack,
            duration: 700.ms,
          );
    }

    return ColoredBox(
      color: t.canvas,
      child: Center(child: brand),
    );
  }
}
