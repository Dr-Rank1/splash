import 'package:flutter/material.dart';
import 'package:liquid_progress_indicator_v2/liquid_progress_indicator.dart';
import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Ultra-minimal bottom-left target/tank/mess (+ optional secondary/noise) + collapsible pouch.
class BottomMetersHud extends StatelessWidget {
  const BottomMetersHud({
    super.key,
    required this.bowlFill,
    required this.bladder,
    required this.messRatio,
    required this.angleDeg,
    required this.force,
    required this.targetKind,
    this.secondaryFill,
    this.stealthNoise,
    this.supplies = const {},
    this.pouchOpen = false,
    this.onTogglePouch,
    this.onUseSupply,
  });

  final double bowlFill;
  final double bladder;
  final double messRatio;
  final double angleDeg;
  final double force;
  final TargetKind targetKind;
  final double? secondaryFill;
  final double? stealthNoise;
  final Map<SupplyKind, int> supplies;
  final bool pouchOpen;
  final VoidCallback? onTogglePouch;
  final ValueChanged<SupplyKind>? onUseSupply;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activeBoosts = [
      SupplyKind.extraTime,
      SupplyKind.steadyHand,
      SupplyKind.reserveTank,
    ].where((k) => (supplies[k] ?? 0) > 0).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: (pouchOpen && activeBoosts.isNotEmpty)
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: activeBoosts.map((kind) {
                        final count = supplies[kind] ?? 0;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: GestureDetector(
                            onTap: () => onUseSupply?.call(kind),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceAlt,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${l10n.supplyShort(kind)} x$count',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.86),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.8),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: LiquidCircularProgressIndicator(
                      value: bowlFill.clamp(0.04, 1.0),
                      backgroundColor: AppColors.surfaceAlt,
                      valueColor: const AlwaysStoppedAnimation(AppColors.azure),
                      borderWidth: 1.5,
                      borderColor: AppColors.border,
                    ),
                  ),
                  const SizedBox(width: 9),
                  _SlenderMeter(
                    label: l10n.gaugeLabel(targetKind),
                    percent: bowlFill,
                    color: AppColors.azure,
                  ),
                  if (secondaryFill != null) ...[
                    const SizedBox(width: 11),
                    _SlenderMeter(
                      label: l10n.hud2nd,
                      percent: secondaryFill!,
                      color: AppColors.mint,
                    ),
                  ],
                  const SizedBox(width: 11),
                  _SlenderMeter(
                    label: l10n.hudTank,
                    percent: bladder,
                    color: AppColors.gold,
                  ),
                  const SizedBox(width: 11),
                  _SlenderMeter(
                    label: l10n.hudMess,
                    percent: messRatio,
                    color:
                        messRatio > 0.65 ? AppColors.coral : AppColors.goldLip,
                  ),
                  if (stealthNoise != null) ...[
                    const SizedBox(width: 11),
                    _SlenderMeter(
                      label: l10n.hudNoise,
                      percent: stealthNoise!,
                      color: stealthNoise! > 0.6
                          ? AppColors.coral
                          : AppColors.violet,
                    ),
                  ],
                ],
              ),
            ),
            if (activeBoosts.isNotEmpty && onTogglePouch != null) ...[
              const SizedBox(width: 6),
              Material(
                color: pouchOpen
                    ? AppColors.azure
                    : AppColors.surface.withValues(alpha: 0.86),
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onTogglePouch,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: pouchOpen ? AppColors.azureLip : AppColors.border,
                      ),
                    ),
                    child: Icon(
                      Icons.backpack_rounded,
                      size: 16,
                      color: pouchOpen ? Colors.white : AppColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _SlenderMeter extends StatelessWidget {
  const _SlenderMeter({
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
              '$label ',
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: AppColors.inkMuted,
              ),
            ),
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
        SizedBox(
          width: 48,
          height: 5,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Stack(
              children: [
                Container(color: AppColors.surfaceAlt),
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 90),
                  alignment: Alignment.centerLeft,
                  widthFactor: p <= 0 ? 0.01 : p,
                  child: Container(color: color),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Minimal tactile floating FLOW pill with slide-vertical pressure & burst-charge support.
class FlowButton extends StatefulWidget {
  const FlowButton({
    super.key,
    required this.isFlowing,
    required this.toggleMode,
    required this.autoFlowOnAim,
    required this.onFlowChanged,
    this.flowPressure = 1.0,
    this.pressureFlowEnabled = true,
    this.onPressureChanged,
    this.burstMode = false,
    this.burstCharge = 0.0,
    this.isChargingBurst = false,
    this.onBurstRelease,
    this.urgentPulse = false,
    this.customLabel,
    this.customColor,
  });

  final bool isFlowing;
  final bool toggleMode;
  final bool autoFlowOnAim;
  final ValueChanged<bool> onFlowChanged;
  final double flowPressure;
  final bool pressureFlowEnabled;
  final ValueChanged<double>? onPressureChanged;
  final bool burstMode;
  final double burstCharge;
  final bool isChargingBurst;
  final VoidCallback? onBurstRelease;
  final bool urgentPulse;
  final String? customLabel;
  final Color? customColor;

  @override
  State<FlowButton> createState() => _FlowButtonState();
}

class _FlowButtonState extends State<FlowButton> {
  int? _activePointer;
  double? _startY;
  double _startPressure = 1.0;

  void _releasePointer(int pointer) {
    if (_activePointer == pointer) {
      _activePointer = null;
      _startY = null;
      if (widget.burstMode) {
        widget.onBurstRelease?.call();
      } else {
        widget.onFlowChanged(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activeState = widget.burstMode ? widget.isChargingBurst : widget.isFlowing;
    final bg = widget.customColor ??
        (activeState ? AppColors.gold : AppColors.azure);
    final lip = activeState
        ? AppColors.goldLip
        : (widget.urgentPulse ? AppColors.coral : AppColors.azureLip);
    final pressureRatio = widget.burstMode
        ? widget.burstCharge.clamp(0.05, 1.0)
        : ((widget.flowPressure - 0.45) / (1.30 - 0.45)).clamp(0.05, 1.0);
    final labelText = widget.customLabel ??
        (widget.burstMode
            ? (widget.isChargingBurst ? l10n.charging : l10n.charge)
            : (widget.isFlowing ? l10n.flowing : l10n.flow));

    final buttonVisual = AnimatedScale(
      scale: activeState ? 0.95 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 130),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: (!activeState && widget.urgentPulse)
                ? AppColors.coral
                : lip,
            width: (!activeState && widget.urgentPulse) ? 2.5 : 1.5,
          ),
          boxShadow: [
            if (!activeState)
              BoxShadow(
                color: lip,
                offset: const Offset(0, 3),
              ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.burstMode
                      ? Icons.bolt_rounded
                      : (activeState
                          ? Icons.water_drop_rounded
                          : Icons.play_arrow_rounded),
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  labelText,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
            if ((widget.pressureFlowEnabled && widget.isFlowing) ||
                (widget.burstMode && widget.isChargingBurst))
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: SizedBox(
                  width: 56,
                  height: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: pressureRatio,
                      backgroundColor: Colors.white.withValues(alpha: 0.3),
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (widget.toggleMode) {
      return Semantics(
        button: true,
        label: widget.isFlowing ? l10n.stopStream : l10n.startStream,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onFlowChanged(!widget.isFlowing),
          child: buttonVisual,
        ),
      );
    }

    return Semantics(
      button: true,
      label: l10n.holdToStream,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          if (_activePointer == null) {
            _activePointer = event.pointer;
            _startY = event.position.dy;
            _startPressure = widget.flowPressure;
            widget.onFlowChanged(true);
          }
        },
        onPointerMove: (event) {
          if (_activePointer == event.pointer &&
              widget.pressureFlowEnabled &&
              _startY != null &&
              widget.onPressureChanged != null) {
            final dy = _startY! - event.position.dy; // slide up -> more pressure
            final next = (_startPressure + dy / 110.0).clamp(0.45, 1.30);
            widget.onPressureChanged!(next);
          }
        },
        onPointerUp: (event) => _releasePointer(event.pointer),
        onPointerCancel: (event) => _releasePointer(event.pointer),
        child: buttonVisual,
      ),
    );
  }
}
