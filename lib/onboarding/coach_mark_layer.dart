import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../ui/ui.dart';
import 'coach_mark_controller.dart';

/// Non-blocking coach-mark overlay. Scrim and hand ignore pointers so the
/// engine/HUD keep receiving gestures; only Skip / tooltip actions consume taps.
class CoachMarkLayer extends StatelessWidget {
  const CoachMarkLayer({
    super.key,
    required this.controller,
    this.reducedMotion = false,
    this.onSkipAll,
  });

  final CoachMarkController controller;
  final bool reducedMotion;
  final VoidCallback? onSkipAll;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final step = controller.current;
        if (step == null) return const SizedBox.shrink();
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: _CoachScrim(
                targetKey: step.targetKey,
                reducedMotion: reducedMotion,
              ),
            ),
            if (step.handGesture != CoachMarkHandGesture.none)
              IgnorePointer(
                child: _AnimatedHand(
                  gesture: step.handGesture,
                  targetKey: step.targetKey,
                  reducedMotion: reducedMotion,
                ),
              ),
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _CoachTooltip(
                    step: step,
                    index: controller.index,
                    total: controller.length,
                    onSkip: step.skippable ? controller.skip : null,
                    onSkipAll: onSkipAll ?? controller.skipAll,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CoachScrim extends StatelessWidget {
  const _CoachScrim({required this.targetKey, required this.reducedMotion});

  final GlobalKey? targetKey;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Rect? hole;
    final ctx = targetKey?.currentContext;
    if (ctx != null) {
      final box = ctx.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final origin = box.localToGlobal(Offset.zero);
        hole = origin & box.size;
      }
    }

    return CustomPaint(
      painter: _ScrimPainter(
        hole: hole,
        color: t.ink.withValues(alpha: 0.45),
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ScrimPainter extends CustomPainter {
  _ScrimPainter({required this.hole, required this.color});

  final Rect? hole;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    if (hole != null) {
      final padded = hole!.inflate(10);
      final cut = Path()
        ..addRRect(
          RRect.fromRectAndRadius(padded, const Radius.circular(14)),
        );
      canvas.drawPath(
        Path.combine(PathOperation.difference, full, cut),
        Paint()..color = color,
      );
    } else {
      canvas.drawRect(Offset.zero & size, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _ScrimPainter old) =>
      old.hole != hole || old.color != color;
}

class _CoachTooltip extends StatelessWidget {
  const _CoachTooltip({
    required this.step,
    required this.index,
    required this.total,
    required this.onSkip,
    required this.onSkipAll,
  });

  final CoachMarkStep step;
  final int index;
  final int total;
  final VoidCallback? onSkip;
  final VoidCallback onSkipAll;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Material(
      color: t.surface,
      elevation: 6,
      borderRadius: BorderRadius.circular(t.radiusMd),
      child: Padding(
        padding: EdgeInsets.all(t.space3),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(step.title, style: t.title.copyWith(color: t.ink)),
                  ),
                  Text(
                    '${index + 1}/$total',
                    style: t.caption.copyWith(color: t.inkSoft),
                  ),
                ],
              ),
              SizedBox(height: t.space1),
              Text(step.body, style: t.body.copyWith(color: t.inkSoft)),
              SizedBox(height: t.space2),
              Row(
                children: [
                  TextButton(
                    onPressed: onSkipAll,
                    child: Text(l10n.onboardingSkipAll),
                  ),
                  const Spacer(),
                  if (onSkip != null)
                    SplashButton(
                      variant: SplashButtonVariant.secondary,
                      size: SplashButtonSize.s,
                      onPressed: onSkip,
                      child: Text(l10n.skip),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedHand extends StatefulWidget {
  const _AnimatedHand({
    required this.gesture,
    required this.targetKey,
    required this.reducedMotion,
  });

  final CoachMarkHandGesture gesture;
  final GlobalKey? targetKey;
  final bool reducedMotion;

  @override
  State<_AnimatedHand> createState() => _AnimatedHandState();
}

class _AnimatedHandState extends State<_AnimatedHand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (!widget.reducedMotion) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _AnimatedHand oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reducedMotion) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Offset pos = Offset(
      MediaQuery.sizeOf(context).width * 0.28,
      MediaQuery.sizeOf(context).height * 0.55,
    );
    final ctx = widget.targetKey?.currentContext;
    if (ctx != null) {
      final box = ctx.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        pos = box.localToGlobal(box.size.center(Offset.zero));
      }
    }

    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final v = widget.reducedMotion ? 0.0 : _c.value;
        final dx = widget.gesture == CoachMarkHandGesture.aimPull
            ? -18 * math.sin(v * math.pi)
            : 0.0;
        final dy = widget.gesture == CoachMarkHandGesture.tap
            ? 10 * math.sin(v * math.pi)
            : 12 * (1 - v);
        return Positioned(
          left: pos.dx - 18 + dx,
          top: pos.dy - 8 + dy,
          child: Icon(
            Icons.touch_app_rounded,
            size: 36,
            color: t.gold,
          ),
        );
      },
    );
  }
}
