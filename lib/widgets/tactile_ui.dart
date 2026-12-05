import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Clean tactile 3D arcade push-button (no dark AI glow borders).
class TactileButton extends StatefulWidget {
  const TactileButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.backgroundColor = AppColors.azure,
    this.lipColor = AppColors.azureLip,
    this.foregroundColor = Colors.white,
    this.borderRadius = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.lipHeight = 4,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Color backgroundColor;
  final Color lipColor;
  final Color foregroundColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double lipHeight;

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final bg = enabled ? widget.backgroundColor : AppColors.surfaceAlt;
    final lip = enabled ? widget.lipColor : AppColors.border;
    final fg = enabled ? widget.foregroundColor : AppColors.inkMuted;
    final drop = (_pressed && enabled) ? widget.lipHeight : 0.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 65),
        margin: EdgeInsets.only(top: drop),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: lip, width: 1.5),
          boxShadow: [
            if (!_pressed || !enabled)
              BoxShadow(
                color: lip,
                offset: Offset(0, widget.lipHeight),
                blurRadius: 0,
              ),
          ],
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w800,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: fg),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Crisp white surface card with clean border & subtle tactile bottom lip.
class CleanCard extends StatelessWidget {
  const CleanCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.borderRadius = 18,
    this.borderColor = AppColors.border,
    this.backgroundColor = AppColors.surface,
    this.lipHeight = 3,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color borderColor;
  final Color backgroundColor;
  final double lipHeight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final body = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          if (lipHeight > 0)
            BoxShadow(
              color: borderColor,
              offset: Offset(0, lipHeight),
              blurRadius: 0,
            ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return body;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: body,
      ),
    );
  }
}
