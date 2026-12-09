import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';

import '../../l10n/l10n_ext.dart';
import '../../ui/ui.dart';
import '../tactile_ui.dart';
import 'bonus_wheel_prize.dart';

/// Modal fortune wheel used by the optional Bonus spin button.
class BonusWheelDialog extends StatefulWidget {
  const BonusWheelDialog({super.key});

  @override
  State<BonusWheelDialog> createState() => _BonusWheelDialogState();
}

class _BonusWheelDialogState extends State<BonusWheelDialog> {
  final StreamController<int> _selected = StreamController<int>.broadcast();
  final int _rolledIndex =
      math.Random().nextInt(BonusWheelPrize.values.length);
  bool _spinning = false;
  bool _finished = false;

  @override
  void dispose() {
    _selected.close();
    super.dispose();
  }

  void _spinNow() {
    if (_spinning || _finished) return;
    setState(() => _spinning = true);
    _selected.add(_rolledIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final prize = BonusWheelPrize.values[_rolledIndex];
    final sliceColors = [
      t.azure,
      t.mint,
      t.goldDeep,
      t.coral,
      t.violet,
      t.azureDeep,
    ];

    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(t.radiusLg),
        side: BorderSide(color: t.line, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: EdgeInsets.all(t.space4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.bonusPrizeWheel,
                style: t.title.copyWith(color: t.ink),
              ),
              SizedBox(height: t.space3),
              SizedBox(
                height: 196,
                width: 196,
                child: FortuneWheel(
                  selected: _selected.stream,
                  animateFirst: false,
                  hapticImpact: HapticImpact.light,
                  duration: const Duration(milliseconds: 2200),
                  onAnimationEnd: () {
                    if (mounted) {
                      setState(() {
                        _spinning = false;
                        _finished = true;
                      });
                    }
                  },
                  items: [
                    for (var i = 0; i < BonusWheelPrize.values.length; i++)
                      FortuneItem(
                        style: FortuneItemStyle(
                          color: sliceColors[i % sliceColors.length],
                          borderColor: Colors.white,
                          borderWidth: 2,
                          textStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        child: Text(
                          localizedBonusWheelPrize(
                            BonusWheelPrize.values[i],
                            l10n,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: t.space3),
              if (_finished) ...[
                Text(
                  l10n.wonPrize(localizedBonusWheelPrize(prize, l10n)),
                  style: t.body.copyWith(
                    fontWeight: FontWeight.w900,
                    color: t.mint,
                  ),
                ),
                SizedBox(height: t.space3),
                TactileButton(
                  onPressed: () => Navigator.of(context).pop(prize),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  child: Text(l10n.claimReward),
                ),
              ] else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed:
                          _spinning ? null : () => Navigator.of(context).pop(),
                      child: Text(l10n.skip),
                    ),
                    SizedBox(width: t.space2),
                    TactileButton(
                      onPressed: _spinning ? null : _spinNow,
                      backgroundColor: t.goldDeep,
                      lipColor: t.gold,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 10,
                      ),
                      child: Text(_spinning ? l10n.spinning : l10n.spin),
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
