import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/splash_tokens.dart';

/// Round frosted-glass icon button (min 48dp).
class SplashIconButton extends StatefulWidget {
  const SplashIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 48,
    this.onPlaySfx,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final VoidCallback? onPlaySfx;

  @override
  State<SplashIconButton> createState() => _SplashIconButtonState();
}

class _SplashIconButtonState extends State<SplashIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = widget.onPressed != null;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final side = widget.size.clamp(48.0, 72.0);

    final child = AnimatedScale(
      scale: (_pressed && enabled) ? 0.94 : 1.0,
      duration: reduced ? Duration.zero : t.durationFast,
      child: Container(
        width: side,
        height: side,
        decoration: BoxDecoration(
          color: t.glass,
          shape: BoxShape.circle,
          border: Border.all(color: t.glassBorder, width: 1.5),
          boxShadow: enabled ? t.shadowColored(t.azureDeep) : null,
        ),
        child: Icon(
          widget.icon,
          color: enabled ? t.ink : t.inkSoft,
          size: side * 0.42,
        ),
      ),
    );

    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              HapticFeedback.selectionClick();
              widget.onPlaySfx?.call();
              widget.onPressed?.call();
            }
          : null,
      child: child,
    );

    if (widget.tooltip == null) return button;
    return Tooltip(message: widget.tooltip!, child: button);
  }
}
