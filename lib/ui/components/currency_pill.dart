import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:flutter/material.dart';

import '../tokens/splash_tokens.dart';

/// Coin icon + animated flip counter with optional "+N" fly-up.
class CurrencyPill extends StatefulWidget {
  const CurrencyPill({
    super.key,
    required this.coins,
    this.delta,
    this.onTap,
  });

  final int coins;
  final int? delta;
  final VoidCallback? onTap;

  @override
  State<CurrencyPill> createState() => _CurrencyPillState();
}

class _CurrencyPillState extends State<CurrencyPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fly;
  int? _shownDelta;

  @override
  void initState() {
    super.initState();
    _fly = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void didUpdateWidget(covariant CurrencyPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.delta != null &&
        widget.delta != 0 &&
        widget.delta != oldWidget.delta) {
      _shownDelta = widget.delta;
      _fly.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fly.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduced = MediaQuery.disableAnimationsOf(context);

    return GestureDetector(
      onTap: widget.onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: t.space3,
              vertical: t.space2,
            ),
            decoration: BoxDecoration(
              color: t.glass,
              borderRadius: BorderRadius.circular(t.radiusPill),
              border: Border.all(color: t.glassBorder),
              boxShadow: t.shadowColored(t.goldDeep),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.monetization_on_rounded, color: t.gold, size: 20),
                SizedBox(width: t.space2),
                AnimatedFlipCounter(
                  value: widget.coins,
                  duration: reduced ? Duration.zero : t.durationSlow,
                  textStyle: t.label.copyWith(
                    color: t.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          if (_shownDelta != null)
            Positioned(
              right: 8,
              top: -4,
              child: FadeTransition(
                opacity: Tween(begin: 1.0, end: 0.0).animate(_fly),
                child: SlideTransition(
                  position: Tween(
                    begin: Offset.zero,
                    end: const Offset(0, -1.2),
                  ).animate(CurvedAnimation(
                    parent: _fly,
                    curve: t.easeOutCubic,
                  )),
                  child: Text(
                    '+$_shownDelta',
                    style: t.caption.copyWith(
                      color: t.goldDeep,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
