import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Feature-flag ready event strip. Hidden when [enabled] is false.
class HomeEventBanner extends StatelessWidget {
  const HomeEventBanner({
    super.key,
    this.enabled = false,
    this.onTap,
  });

  /// Flip to true when a live event should surface on Home.
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    final t = context.tokens;
    final l10n = context.l10n;
    return Semantics(
      button: onTap != null,
      label: l10n.eventBannerPlaceholder,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(t.radiusMd),
          child: Ink(
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(t.radiusMd),
              gradient: t.heroGradient,
              boxShadow: t.shadowColored(t.azureDeep),
            ),
            child: Center(
              child: Text(
                l10n.eventBannerPlaceholder,
                style: t.label.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
