import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../hud/hud_logic.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'hud_glass.dart';

/// Compact condition chips (wind / gravity / density-thrust-spread) with expand.
class ConditionsStrip extends StatefulWidget {
  const ConditionsStrip({
    super.key,
    required this.physics,
    required this.surgeFlash,
    this.reducedMotion = false,
    this.compact = false,
  });

  final PhysicsParams physics;
  final bool surgeFlash;
  final bool reducedMotion;
  final bool compact;

  @override
  State<ConditionsStrip> createState() => _ConditionsStripState();
}

class _ConditionsStripState extends State<ConditionsStrip>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late final AnimationController _flash;

  @override
  void initState() {
    super.initState();
    _flash = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    if (widget.surgeFlash) _flash.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant ConditionsStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.surgeFlash && !_flash.isAnimating) {
      if (widget.reducedMotion) {
        _flash.value = 1;
      } else {
        _flash.repeat(reverse: true);
      }
    } else if (!widget.surgeFlash && _flash.isAnimating) {
      _flash.stop();
      _flash.value = 0;
    }
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final p = widget.physics;
    final showWind = windActive(p) || widget.surgeFlash;
    final showGravity = densityDiffersFromBaseline(p) || widget.surgeFlash;
    final showDensity = densityDiffersFromBaseline(p) || widget.surgeFlash;
    final showThrust = thrustDiffersFromBaseline(p) || widget.surgeFlash;
    final showSpread = spreadDiffersFromBaseline(p) || widget.surgeFlash;
    final showSway = swayActive(p);

    if (!showWind &&
        !showGravity &&
        !showDensity &&
        !showThrust &&
        !showSpread &&
        !showSway &&
        !widget.surgeFlash) {
      return const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _flash,
      builder: (context, _) {
        final flash = widget.surgeFlash ? _flash.value : 0.0;
        return GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: t.space2,
              vertical: widget.compact ? 4 : 6,
            ),
            decoration: hudGlassDecoration(
              t,
              emphasize: widget.surgeFlash,
              radius: BorderRadius.circular(t.radiusMd),
            ).copyWith(
              border: Border.all(
                color: Color.lerp(t.glassBorder, t.gold, flash)!,
                width: widget.surgeFlash ? 1.8 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.surgeFlash)
                  Padding(
                    padding: EdgeInsets.only(bottom: t.space1),
                    child: Text(
                      l10n.hudSurge,
                      style: t.caption.copyWith(
                        color: t.goldDeep,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                Wrap(
                  spacing: t.space2,
                  runSpacing: 4,
                  children: [
                    if (showWind)
                      _WindChip(
                        draft: p.draft,
                        reducedMotion: widget.reducedMotion,
                      ),
                    if (showGravity)
                      _Chip(
                        icon: Icons.south_rounded,
                        label: 'G ${(p.density).toStringAsFixed(1)}x',
                        color: t.goldDeep,
                      ),
                    if (_expanded || showThrust)
                      _Chip(
                        icon: Icons.speed_rounded,
                        label: 'P ${p.thrust.toStringAsFixed(1)}x',
                        color: t.azureDeep,
                      ),
                    if (_expanded || showSpread)
                      _Chip(
                        icon: Icons.blur_on_rounded,
                        label: 'S ${(p.spread * 100).round()}%',
                        color: t.coral,
                      ),
                    if (_expanded || showSway)
                      _Chip(
                        icon: Icons.waves_rounded,
                        label:
                            '${l10n.hudSway} ${(p.grogginess * 100).round()}%',
                        color: t.violet,
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        SizedBox(width: 3),
        Text(
          label,
          style: t.caption.copyWith(
            color: t.ink,
            fontWeight: FontWeight.w800,
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }
}

class _WindChip extends StatefulWidget {
  const _WindChip({required this.draft, required this.reducedMotion});

  final double draft;
  final bool reducedMotion;

  @override
  State<_WindChip> createState() => _WindChipState();
}

class _WindChipState extends State<_WindChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (!widget.reducedMotion) _spin.repeat();
  }

  @override
  void didUpdateWidget(covariant _WindChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reducedMotion) {
      _spin.stop();
    } else if (!_spin.isAnimating) {
      _spin.repeat();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final left = widget.draft < 0;
    final strength = (widget.draft.abs() * 100).round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _spin,
          builder: (context, child) {
            final wobble = widget.reducedMotion
                ? 0.0
                : math.sin(_spin.value * math.pi * 2) * 0.25;
            return Transform.rotate(
              angle: (left ? math.pi : 0) + wobble,
              child: child,
            );
          },
          child: Icon(Icons.arrow_forward_rounded, size: 13, color: t.mint),
        ),
        SizedBox(width: 3),
        Text(
          '${left ? l10n.hudWindLeft : l10n.hudWindRight} $strength%',
          style: t.caption.copyWith(
            color: t.ink,
            fontWeight: FontWeight.w800,
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }
}
