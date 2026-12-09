import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_physics/flutter_physics.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Logo + rotating quip + equipped character cue for the left/home brand column.
class HomeBrandPanel extends StatefulWidget {
  const HomeBrandPanel({
    super.key,
    required this.progress,
    required this.onLogoTap,
    this.compact = false,
  });

  final PlayerProgress progress;
  final VoidCallback onLogoTap;
  final bool compact;

  @override
  State<HomeBrandPanel> createState() => _HomeBrandPanelState();
}

class _HomeBrandPanelState extends State<HomeBrandPanel> {
  bool _logoBounced = false;
  int _quipIndex = 0;
  Timer? _quipTimer;

  @override
  void initState() {
    super.initState();
    _scheduleQuip();
  }

  @override
  void didUpdateWidget(covariant HomeBrandPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress.reducedMotion != widget.progress.reducedMotion) {
      _scheduleQuip();
    }
  }

  @override
  void dispose() {
    _quipTimer?.cancel();
    super.dispose();
  }

  void _scheduleQuip() {
    _quipTimer?.cancel();
    _quipTimer = null;
    if (widget.progress.reducedMotion) return;
    _quipTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || widget.progress.reducedMotion) return;
      setState(() => _quipIndex = (_quipIndex + 1) % 5);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final quips = [
      l10n.homeQuip1,
      l10n.homeQuip2,
      l10n.homeQuip3,
      l10n.homeQuip4,
      l10n.homeQuip5,
    ];
    final reduced = widget.progress.reducedMotion;

    Widget logo = GestureDetector(
      onTap: () {
        widget.onLogoTap();
        setState(() => _logoBounced = !_logoBounced);
      },
      child: PhysicsBuilder(
        value: _logoBounced ? 1.0 : 0.0,
        lowerBound: -0.4,
        upperBound: 1.4,
        physics: Spring.playful,
        builder: (context, v, child) {
          final s = 1.0 + (v - (v > 0.5 ? 1.0 : 0.0)).abs() * 0.12;
          return Transform.scale(scale: s, child: child);
        },
        child: Image.asset(
          'assets/icon/app_icon.png',
          width: widget.compact ? 56 : 72,
          height: widget.compact ? 56 : 72,
          fit: BoxFit.cover,
        ),
      ),
    );

    if (!reduced) {
      logo = logo
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(begin: -3, end: 3, duration: 2200.ms, curve: Curves.easeInOut);
    }

    final title = Text(
      l10n.brandSplash,
      style: (widget.compact ? t.h1 : t.display).copyWith(
        color: t.ink,
        height: 0.95,
        letterSpacing: -1.0,
      ),
    );

    final column = Column(
      crossAxisAlignment:
          widget.compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.compact) ...[
          logo,
          SizedBox(height: t.space2),
          title,
        ] else
          Row(
            children: [
              logo,
              SizedBox(width: t.space4),
              Expanded(child: title),
            ],
          ),
        SizedBox(height: t.space3),
        AnimatedSwitcher(
          duration: reduced ? Duration.zero : t.durationSlow,
          child: Text(
            quips[_quipIndex],
            key: ValueKey(_quipIndex),
            textAlign: widget.compact ? TextAlign.center : TextAlign.start,
            style: t.body.copyWith(color: t.inkSoft),
          ),
        ),
        SizedBox(height: t.space4),
        _EquippedPreview(progress: widget.progress),
      ],
    );

    Widget fitted = LayoutBuilder(
      builder: (context, constraints) {
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: widget.compact ? Alignment.topCenter : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth),
            child: column,
          ),
        );
      },
    );

    if (reduced) return fitted;
    return fitted
        .animate()
        .fadeIn(duration: 280.ms)
        .slideY(begin: -0.08, end: 0, curve: Curves.easeOutBack, duration: 420.ms);
  }
}

class _EquippedPreview extends StatelessWidget {
  const _EquippedPreview({required this.progress});

  final PlayerProgress progress;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: t.space3, vertical: t.space2),
      decoration: BoxDecoration(
        color: t.glass,
        borderRadius: BorderRadius.circular(t.radiusMd),
        border: Border.all(color: t.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.checkroom_rounded, color: t.azureDeep, size: 20),
          SizedBox(width: t.space2),
          Flexible(
            child: Text(
              '${l10n.hatTitle(progress.equippedHat)} · ${l10n.petTitle(progress.equippedPet)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.caption.copyWith(color: t.ink),
            ),
          ),
        ],
      ),
    );
  }
}
