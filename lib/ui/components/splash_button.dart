import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/splash_tokens.dart';

enum SplashButtonVariant { primary, secondary, danger, ghost }

enum SplashButtonSize { s, m, l }

/// Glossy gel / glass button with press scale, haptic, and optional sfx hook.
class SplashButton extends StatefulWidget {
  const SplashButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = SplashButtonVariant.primary,
    this.size = SplashButtonSize.m,
    this.icon,
    this.loading = false,
    this.expanded = false,
    this.onPlaySfx,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final SplashButtonVariant variant;
  final SplashButtonSize size;
  final IconData? icon;
  final bool loading;
  final bool expanded;
  final VoidCallback? onPlaySfx;

  @override
  State<SplashButton> createState() => _SplashButtonState();
}

class _SplashButtonState extends State<SplashButton> {
  bool _pressed = false;

  EdgeInsets get _padding {
    switch (widget.size) {
      case SplashButtonSize.s:
        return const EdgeInsets.symmetric(horizontal: 14, vertical: 10);
      case SplashButtonSize.m:
        return const EdgeInsets.symmetric(horizontal: 18, vertical: 14);
      case SplashButtonSize.l:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 16);
    }
  }

  double get _minHeight {
    switch (widget.size) {
      case SplashButtonSize.s:
        return 40;
      case SplashButtonSize.m:
        return 48;
      case SplashButtonSize.l:
        return 56;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = widget.onPressed != null && !widget.loading;
    final reduced = MediaQuery.disableAnimationsOf(context);

    late Gradient? gradient;
    late Color bg;
    late Color fg;
    late Color border;
    late List<BoxShadow> shadows;

    switch (widget.variant) {
      case SplashButtonVariant.primary:
        gradient = t.rewardGradient;
        bg = t.gold;
        fg = const Color(0xFF0F2A47);
        border = t.goldDeep;
        shadows = t.shadowColored(t.goldDeep);
      case SplashButtonVariant.secondary:
        gradient = null;
        bg = t.glass;
        fg = t.ink;
        border = t.glassBorder;
        shadows = t.shadowColored(t.azureDeep);
      case SplashButtonVariant.danger:
        gradient = t.dangerGradient;
        bg = t.coral;
        fg = Colors.white;
        border = const Color(0xFFE0445A);
        shadows = t.shadowColored(t.coral);
      case SplashButtonVariant.ghost:
        gradient = null;
        bg = Colors.transparent;
        fg = t.azure;
        border = Colors.transparent;
        shadows = const [];
    }

    if (!enabled) {
      bg = t.line;
      gradient = null;
      fg = t.inkSoft;
      border = t.line;
      shadows = const [];
    }

    final body = AnimatedScale(
      scale: (_pressed && enabled) ? 0.96 : 1.0,
      duration: reduced ? Duration.zero : t.durationFast,
      curve: t.easeOutCubic,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: _minHeight,
          minWidth: widget.expanded ? double.infinity : 48,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: gradient,
            color: gradient == null ? bg : null,
            borderRadius: BorderRadius.circular(t.radiusMd),
            border: Border.all(color: border, width: 1.5),
            boxShadow: (_pressed || !enabled) ? const [] : shadows,
          ),
          child: Stack(
            children: [
              if (enabled &&
                  (widget.variant == SplashButtonVariant.primary ||
                      widget.variant == SplashButtonVariant.danger))
                Positioned(
                  left: 10,
                  right: 10,
                  top: 6,
                  height: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(t.radiusPill),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.55),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: _padding,
                child: DefaultTextStyle.merge(
                  style: t.label.copyWith(color: fg, fontWeight: FontWeight.w700),
                  child: IconTheme.merge(
                    data: IconThemeData(color: fg, size: 20),
                    child: Row(
                      mainAxisSize: widget.expanded
                          ? MainAxisSize.max
                          : MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.loading)
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: fg,
                            ),
                          )
                        else if (widget.icon != null) ...[
                          Icon(widget.icon),
                          SizedBox(width: t.space2),
                        ],
                        Flexible(child: widget.child),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _pressed = false);
                HapticFeedback.lightImpact();
                widget.onPlaySfx?.call();
                widget.onPressed?.call();
              }
            : null,
        child: body,
      ),
    );
  }
}
