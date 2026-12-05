import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Bottom-left crisp white Target Fill, Tank Remaining, and Mess gauges.
class BottomMetersHud extends StatelessWidget {
  const BottomMetersHud({
    super.key,
    required this.bowlFill,
    required this.bladder,
    required this.messRatio,
    required this.angleDeg,
    required this.force,
    this.targetLabel = 'BOWL',
  });

  final double bowlFill;
  final double bladder;
  final double messRatio;
  final double angleDeg;
  final double force;
  final String targetLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: const [
          BoxShadow(color: AppColors.border, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _GaugeChip(
            label: targetLabel,
            percent: bowlFill,
            color: AppColors.azure,
          ),
          const SizedBox(width: 10),
          _GaugeChip(
            label: 'TANK',
            percent: bladder,
            color: AppColors.gold,
          ),
          const SizedBox(width: 10),
          _GaugeChip(
            label: 'MESS',
            percent: messRatio,
            color: messRatio > 0.65 ? AppColors.coral : AppColors.goldLip,
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${angleDeg.round()}° • ${(force * 100).round()}%',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugeChip extends StatelessWidget {
  const _GaugeChip({
    required this.label,
    required this.percent,
    required this.color,
  });

  final String label;
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = percent.clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                color: AppColors.inkSecondary,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '${(p * 100).round()}%',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Container(
          width: 54,
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: p <= 0 ? 0.01 : p,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tactile arcade FLOW button supporting pointer-locked Hold-to-Flow & Tap-to-Toggle.
class FlowButton extends StatefulWidget {
  const FlowButton({
    super.key,
    required this.isFlowing,
    required this.toggleMode,
    required this.autoFlowOnAim,
    required this.onFlowChanged,
    this.urgentPulse = false,
  });

  final bool isFlowing;
  final bool toggleMode;
  final bool autoFlowOnAim;
  final ValueChanged<bool> onFlowChanged;
  final bool urgentPulse;

  @override
  State<FlowButton> createState() => _FlowButtonState();
}

class _FlowButtonState extends State<FlowButton> {
  int? _activePointer;

  void _releasePointer(int pointer) {
    if (_activePointer == pointer) {
      _activePointer = null;
      widget.onFlowChanged(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.isFlowing ? AppColors.gold : AppColors.azure;
    final lip = widget.isFlowing
        ? AppColors.goldLip
        : (widget.urgentPulse ? AppColors.coral : AppColors.azureLip);

    final buttonVisual = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      margin: EdgeInsets.only(top: widget.isFlowing ? 3.0 : 0.0),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (!widget.isFlowing && widget.urgentPulse)
              ? AppColors.coral
              : lip,
          width: (!widget.isFlowing && widget.urgentPulse) ? 2.6 : 1.5,
        ),
        boxShadow: [
          if (!widget.isFlowing)
            BoxShadow(
              color: lip,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.isFlowing
                ? Icons.water_drop_rounded
                : Icons.play_arrow_rounded,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(width: 6),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isFlowing ? 'FLOWING!' : 'FLOW',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                widget.autoFlowOnAim
                    ? 'Auto on drag • or hold'
                    : (widget.toggleMode
                        ? (widget.isFlowing ? 'Tap to stop' : 'Tap to start')
                        : 'Hold to stream'),
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withValues(alpha: 0.90),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (widget.toggleMode) {
      return Semantics(
        button: true,
        label: widget.isFlowing ? 'Stop stream' : 'Start stream',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onFlowChanged(!widget.isFlowing),
          child: buttonVisual,
        ),
      );
    }

    return Semantics(
      button: true,
      label: 'Hold to stream',
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          if (_activePointer == null) {
            _activePointer = event.pointer;
            widget.onFlowChanged(true);
          }
        },
        onPointerUp: (event) => _releasePointer(event.pointer),
        onPointerCancel: (event) => _releasePointer(event.pointer),
        child: buttonVisual,
      ),
    );
  }
}
