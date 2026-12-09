import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'hud_glass.dart';
import 'top_right_hud.dart';

/// Glass tray of usable supplies; [onUse] should trigger fly-to-meter UX.
class SupplyPouchTray extends StatelessWidget {
  const SupplyPouchTray({
    super.key,
    required this.supplies,
    required this.open,
    required this.onUse,
    this.reducedMotion = false,
  });

  final Map<SupplyKind, int> supplies;
  final bool open;
  final ValueChanged<SupplyKind> onUse;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final active = activeBoostKinds(supplies);

    return AnimatedSlide(
      offset: open && active.isNotEmpty ? Offset.zero : const Offset(0, 1.1),
      duration: reducedMotion ? Duration.zero : t.durationNormal,
      curve: t.easeOutCubic,
      child: AnimatedOpacity(
        opacity: open && active.isNotEmpty ? 1 : 0,
        duration: reducedMotion ? Duration.zero : t.durationFast,
        child: IgnorePointer(
          ignoring: !open || active.isEmpty,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: t.space3,
              vertical: t.space2,
            ),
            decoration: hudGlassDecoration(
              t,
              radius: BorderRadius.circular(t.radiusMd),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: active.map((kind) {
                final count = supplies[kind] ?? 0;
                return Padding(
                  padding: EdgeInsets.only(right: t.space2),
                  child: Semantics(
                    button: true,
                    label: '${l10n.supplyShort(kind)} x$count',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => onUse(kind),
                        borderRadius: BorderRadius.circular(t.radiusSm),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: t.space2,
                            vertical: t.space1,
                          ),
                          decoration: BoxDecoration(
                            color: t.surface.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(t.radiusSm),
                            border: Border.all(color: t.line),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _iconFor(kind),
                                size: 16,
                                color: t.azureDeep,
                              ),
                              SizedBox(width: t.space1),
                              Text(
                                'x$count',
                                style: t.caption.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: t.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconFor(SupplyKind kind) => switch (kind) {
        SupplyKind.extraTime => Icons.timer_rounded,
        SupplyKind.steadyHand => Icons.back_hand_rounded,
        SupplyKind.reserveTank => Icons.local_drink_rounded,
        SupplyKind.extraChance => Icons.favorite_rounded,
      };
}

/// Overlay that animates a supply icon from pouch toward a meter anchor.
class SupplyFlyBurst extends StatefulWidget {
  const SupplyFlyBurst({
    super.key,
    required this.kind,
    required this.from,
    required this.to,
    required this.onDone,
    this.reducedMotion = false,
  });

  final SupplyKind kind;
  final Offset from;
  final Offset to;
  final VoidCallback onDone;
  final bool reducedMotion;

  @override
  State<SupplyFlyBurst> createState() => _SupplyFlyBurstState();
}

class _SupplyFlyBurstState extends State<SupplyFlyBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: widget.reducedMotion
          ? const Duration(milliseconds: 1)
          : const Duration(milliseconds: 420),
    )..forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final p = CurvedAnimation(parent: _c, curve: t.easeOutCubic).value;
        final pos = Offset.lerp(widget.from, widget.to, p)!;
        return Positioned(
          left: pos.dx - 12,
          top: pos.dy - 12,
          child: Opacity(
            opacity: 1 - p * 0.2,
            child: child,
          ),
        );
      },
      child: Icon(
        switch (widget.kind) {
          SupplyKind.extraTime => Icons.timer_rounded,
          SupplyKind.steadyHand => Icons.back_hand_rounded,
          SupplyKind.reserveTank => Icons.local_drink_rounded,
          SupplyKind.extraChance => Icons.favorite_rounded,
        },
        color: t.goldDeep,
        size: 24,
      ),
    );
  }
}
