import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../ui/components/glass_card.dart';
import '../ui/components/splash_button.dart';

/// Legacy tactile button — delegates to [SplashButton] so old call sites
/// inherit Splash Glass styling while keeping the familiar API.
class TactileButton extends StatelessWidget {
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

  SplashButtonVariant get _variant {
    if (backgroundColor == AppColors.coral ||
        backgroundColor == AppColors.coralLip) {
      return SplashButtonVariant.danger;
    }
    if (backgroundColor == AppColors.gold ||
        backgroundColor == AppColors.goldLip ||
        lipColor == AppColors.goldLip) {
      return SplashButtonVariant.primary;
    }
    if (backgroundColor == Colors.transparent) {
      return SplashButtonVariant.ghost;
    }
    return SplashButtonVariant.secondary;
  }

  @override
  Widget build(BuildContext context) {
    return SplashButton(
      onPressed: onPressed,
      variant: _variant,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: foregroundColor, fontWeight: FontWeight.w800),
        child: IconTheme.merge(
          data: IconThemeData(color: foregroundColor),
          child: child,
        ),
      ),
    );
  }
}

/// Legacy card — now a thin wrapper around [GlassCard].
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
    return GlassCard(
      opaque: true,
      padding: padding,
      onTap: onTap,
      child: child,
    );
  }
}
