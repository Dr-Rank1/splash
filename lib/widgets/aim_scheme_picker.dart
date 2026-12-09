import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../aim/aim_scheme.dart';
import '../l10n/l10n_ext.dart';
import '../ui/tokens/splash_tokens.dart';

/// Aim scheme choice chips with a tiny looping preview per scheme.
class AimSchemePicker extends StatelessWidget {
  const AimSchemePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.reducedMotion = false,
    this.schemes,
  });

  final AimScheme value;
  final ValueChanged<AimScheme> onChanged;
  final bool reducedMotion;

  /// Subset of schemes to offer (defaults to all).
  final List<AimScheme>? schemes;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    String label(AimScheme s) => switch (s) {
          AimScheme.knob => l10n.aimSchemeKnob,
          AimScheme.slingshot => l10n.aimSchemeSlingshot,
          AimScheme.tapToAim => l10n.aimSchemeTapToAim,
          AimScheme.joystick => l10n.aimSchemeJoystick,
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.aimSchemeTitle, style: t.label),
        SizedBox(height: t.space2),
        Material(
          type: MaterialType.transparency,
          child: Wrap(
            spacing: t.space2,
            runSpacing: t.space2,
            children: (schemes ?? AimScheme.values).map((s) {
              final selected = value == s;
              return ChoiceChip(
                label: Text(label(s)),
                selected: selected,
                onSelected: (_) => onChanged(s),
              );
            }).toList(),
          ),
        ),
        SizedBox(height: t.space3),
        SizedBox(
          height: 72,
          child: _AimPreview(scheme: value, reducedMotion: reducedMotion),
        ),
      ],
    );
  }
}

class _AimPreview extends StatefulWidget {
  const _AimPreview({required this.scheme, required this.reducedMotion});

  final AimScheme scheme;
  final bool reducedMotion;

  @override
  State<_AimPreview> createState() => _AimPreviewState();
}

class _AimPreviewState extends State<_AimPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (!widget.reducedMotion) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _AimPreview oldWidget) {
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
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return CustomPaint(
          painter: _PreviewPainter(
            scheme: widget.scheme,
            t: _c.value,
            azure: t.azure,
            gold: t.gold,
            coral: t.coral,
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _PreviewPainter extends CustomPainter {
  _PreviewPainter({
    required this.scheme,
    required this.t,
    required this.azure,
    required this.gold,
    required this.coral,
  });

  final AimScheme scheme;
  final double t;
  final Color azure;
  final Color gold;
  final Color coral;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width * 0.22, size.height * 0.62);
    canvas.drawCircle(origin, 6, Paint()..color = azure);

    switch (scheme) {
      case AimScheme.knob:
        final ang = (-25 + t * 40) * math.pi / 180;
        final knob = origin + Offset(math.cos(ang) * 40, -math.sin(ang) * 40);
        canvas.drawLine(origin, knob, Paint()..color = azure..strokeWidth = 3);
        canvas.drawCircle(knob, 7, Paint()..color = gold);
      case AimScheme.slingshot:
        final pull = origin + Offset(-18 - t * 28, 8 + t * 10);
        canvas.drawLine(origin, pull, Paint()..color = coral..strokeWidth = 2.5);
        canvas.drawCircle(pull, 6, Paint()..color = gold);
        for (var i = 1; i <= 6; i++) {
          final p = origin + Offset(i * 12.0, -i * (6 + t * 4));
          canvas.drawCircle(
            p,
            2.5,
            Paint()..color = azure.withValues(alpha: 1 - i / 7),
          );
        }
      case AimScheme.tapToAim:
        final target = Offset(size.width * 0.72, size.height * 0.35);
        canvas.drawCircle(target, 10 + t * 4, Paint()..color = gold.withValues(alpha: 0.35));
        canvas.drawCircle(target, 5, Paint()..color = gold);
        for (var i = 1; i <= 5; i++) {
          final p = Offset.lerp(origin, target, i / 6)!;
          canvas.drawCircle(p, 2.2, Paint()..color = azure);
        }
      case AimScheme.joystick:
        final base = Offset(size.width * 0.5, size.height * 0.55);
        canvas.drawCircle(base, 22, Paint()..color = azure.withValues(alpha: 0.2));
        final stick = base + Offset(math.cos(t * math.pi) * 12, -math.sin(t * math.pi) * 10);
        canvas.drawCircle(stick, 10, Paint()..color = azure);
    }
  }

  @override
  bool shouldRepaint(covariant _PreviewPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.scheme != scheme;
}
