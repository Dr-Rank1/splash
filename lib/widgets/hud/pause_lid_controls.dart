import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'hud_glass.dart';

/// Top-left round glass pause + optional lid toggle.
class PauseLidControls extends StatelessWidget {
  const PauseLidControls({
    super.key,
    required this.onPause,
    this.onFlipLid,
    this.lidOpen = true,
    this.compact = false,
  });

  final VoidCallback onPause;
  final VoidCallback? onFlipLid;
  final bool lidOpen;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final size = compact ? 40.0 : 44.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: l10n.pause,
          child: Tooltip(
            message: l10n.pause,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPause,
                customBorder: const CircleBorder(),
                child: Container(
                  width: size,
                  height: size,
                  decoration: hudGlassDecoration(t, radius: BorderRadius.circular(size)),
                  child: Icon(Icons.pause_rounded, color: t.ink, size: size * 0.45),
                ),
              ),
            ),
          ),
        ),
        if (onFlipLid != null) ...[
          SizedBox(width: t.space2),
          Semantics(
            button: true,
            label: lidOpen ? l10n.lid : l10n.liftLid,
            child: Tooltip(
              message: lidOpen ? l10n.lid : l10n.liftLid,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onFlipLid,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: hudGlassDecoration(
                      t,
                      emphasize: !lidOpen,
                      radius: BorderRadius.circular(size),
                    ),
                    child: Icon(
                      lidOpen
                          ? Icons.door_front_door_outlined
                          : Icons.door_sliding_outlined,
                      color: lidOpen ? t.ink : t.goldDeep,
                      size: size * 0.42,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
