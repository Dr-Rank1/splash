import 'package:flutter/material.dart';

import '../../hud/hud_logic.dart';
import '../../l10n/l10n_ext.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'hud_glass.dart';

/// Dismissible first-time gadget tip with a tiny looping illustration.
class GadgetTipCard extends StatefulWidget {
  const GadgetTipCard({
    super.key,
    required this.tipId,
    required this.onDismiss,
    this.reducedMotion = false,
  });

  final String tipId;
  final VoidCallback onDismiss;
  final bool reducedMotion;

  @override
  State<GadgetTipCard> createState() => _GadgetTipCardState();
}

class _GadgetTipCardState extends State<GadgetTipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob;

  @override
  void initState() {
    super.initState();
    _bob = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (!widget.reducedMotion) _bob.repeat(reverse: true);
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final title = l10n.gadgetTipTitle(widget.tipId);
    final body = l10n.gadgetTipBody(widget.tipId);

    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: EdgeInsets.all(t.space3),
        decoration: hudGlassDecoration(
          t,
          emphasize: true,
          radius: BorderRadius.circular(t.radiusMd),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedBuilder(
              animation: _bob,
              builder: (context, child) {
                final dy = widget.reducedMotion ? 0.0 : (_bob.value - 0.5) * 6;
                return Transform.translate(offset: Offset(0, dy), child: child);
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: t.heroGradient,
                ),
                child: Icon(_iconFor(widget.tipId), color: Colors.white),
              ),
            ),
            SizedBox(width: t.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: t.label.copyWith(fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: t.space1),
                  Text(body, style: t.caption.copyWith(color: t.inkSoft)),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.close,
              onPressed: widget.onDismiss,
              icon: Icon(Icons.close_rounded, color: t.inkSoft, size: 18),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String id) => switch (id) {
        GadgetTipIds.portal => Icons.sync_alt_rounded,
        GadgetTipIds.mirror => Icons.flip_rounded,
        GadgetTipIds.ice => Icons.ac_unit_rounded,
        GadgetTipIds.vent => Icons.air_rounded,
        GadgetTipIds.gravityOrb => Icons.bubble_chart_rounded,
        GadgetTipIds.windVane => Icons.explore_rounded,
        GadgetTipIds.sponge => Icons.square_rounded,
        GadgetTipIds.bumper => Icons.sports_baseball_rounded,
        GadgetTipIds.blocker => Icons.block_rounded,
        GadgetTipIds.waterwheel => Icons.cyclone_rounded,
        GadgetTipIds.boss => Icons.dangerous_rounded,
        _ => Icons.lightbulb_rounded,
      };
}
