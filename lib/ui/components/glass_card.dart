import 'package:flutter/material.dart';

import '../tokens/splash_tokens.dart';

/// Frosted-glass surface card with soft colored shadow.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.opaque = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool opaque;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final radius = BorderRadius.circular(t.radiusMd);
    final body = Container(
      padding: padding ?? EdgeInsets.all(t.space4),
      decoration: BoxDecoration(
        color: opaque ? t.surface : t.glass,
        borderRadius: radius,
        border: Border.all(color: t.glassBorder, width: 1),
        boxShadow: t.shadowColored(t.azureDeep),
      ),
      // Material so chips / ink children work outside a Scaffold.
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        child: child,
      ),
    );

    if (onTap == null) return body;
    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: body,
      ),
    );
  }
}
