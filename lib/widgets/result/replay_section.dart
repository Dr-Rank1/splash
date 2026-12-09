import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';

/// Collapsible "Watch replay" scrubber for captured [ReplayFrame]s.
class ReplaySection extends StatefulWidget {
  const ReplaySection({
    super.key,
    required this.frames,
    this.initiallyExpanded = false,
  });

  final List<ReplayFrame> frames;
  final bool initiallyExpanded;

  @override
  State<ReplaySection> createState() => _ReplaySectionState();
}

class _ReplaySectionState extends State<ReplaySection> {
  late bool _expanded;
  late int _index;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _index = widget.frames.isEmpty ? 0 : widget.frames.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.frames.length < 2) return const SizedBox.shrink();
    final t = context.tokens;
    final l10n = context.l10n;
    final max = (widget.frames.length - 1).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: _expanded ? l10n.hideReplay : l10n.watchReplay,
          child: TextButton.icon(
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: Icon(
              _expanded ? Icons.expand_less : Icons.play_arrow_rounded,
              size: 18,
              color: t.azure,
            ),
            label: Text(
              _expanded ? l10n.hideReplay : l10n.watchReplay,
              style: t.label.copyWith(color: t.azureDeep),
            ),
          ),
        ),
        if (_expanded) ...[
          SizedBox(height: t.space2),
          Container(
            height: 92,
            decoration: BoxDecoration(
              color: t.canvas,
              borderRadius: BorderRadius.circular(t.radiusMd),
              border: Border.all(color: t.line),
            ),
            child: CustomPaint(
              painter: MiniReplayPainter(
                frame: widget.frames[_index.clamp(0, widget.frames.length - 1)],
                azure: t.azure,
                gold: t.gold,
                mint: t.mint,
                line: t.line,
              ),
            ),
          ),
          Slider(
            value: _index.toDouble().clamp(0, max),
            min: 0,
            max: max,
            onChanged: (v) => setState(() => _index = v.round()),
          ),
        ],
      ],
    );
  }
}

/// Mini top-down scrub painter for a single replay frame.
class MiniReplayPainter extends CustomPainter {
  MiniReplayPainter({
    required this.frame,
    required this.azure,
    required this.gold,
    required this.mint,
    required this.line,
  });

  final ReplayFrame frame;
  final Color azure;
  final Color gold;
  final Color mint;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 1000.0;
    final sy = size.height / 560.0;
    canvas.save();
    canvas.scale(sx, sy);

    canvas.drawLine(
      const Offset(0, 470),
      const Offset(1000, 470),
      Paint()
        ..color = line
        ..strokeWidth = 6,
    );
    canvas.drawCircle(const Offset(148, 410), 22, Paint()..color = azure);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(690, 390, 90, 80),
        const Radius.circular(14),
      ),
      Paint()..color = mint.withValues(alpha: 0.45),
    );
    final dropPaint = Paint()..color = gold;
    for (final pt in frame.particles) {
      canvas.drawCircle(pt, 9, dropPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MiniReplayPainter old) =>
      old.frame != frame || old.azure != azure;
}
