import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../live/remote_config_service.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Feature-flag + Remote Config event strip.
class HomeEventBanner extends StatelessWidget {
  const HomeEventBanner({
    super.key,
    this.enabled = false,
    this.config,
    this.onTap,
  });

  final bool enabled;
  final EventBannerConfig? config;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    if (config != null && !config!.enabled) return const SizedBox.shrink();

    final t = context.tokens;
    final l10n = context.l10n;
    final title = config?.title ?? l10n.eventBannerPlaceholder;
    return Semantics(
      button: onTap != null,
      label: title,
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
                title,
                style: t.label.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
