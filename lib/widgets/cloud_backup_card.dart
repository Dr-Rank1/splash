import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../live/auth_service.dart';
import '../live/live_services.dart';
import '../models/game_models.dart';
import '../ui/ui.dart';

/// "Sign in to back up your progress" — Settings + post–stage 5 prompt.
class CloudBackupCard extends StatelessWidget {
  const CloudBackupCard({
    super.key,
    required this.progress,
    required this.live,
    required this.onProgressChanged,
    this.compact = false,
  });

  final PlayerProgress progress;
  final LiveServices live;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final bool compact;

  bool get _visible {
    if (progress.cloudBackupDismissed) return false;
    final user = live.auth.currentUser;
    if (user != null && !user.isAnonymous) return false;
    return true;
  }

  Future<void> _signIn(BuildContext context) async {
    final l10n = context.l10n;
    if (!live.auth.isConfigured) {
      if (context.mounted) {
        SplashToast.show(context, title: l10n.cloudBackupUnavailable);
      }
      return;
    }
    AuthUser? user = await live.auth.signInAnonymously();
    user = await live.auth.linkGoogle() ?? user;
    if (user == null) {
      if (context.mounted) {
        SplashToast.show(context, title: l10n.cloudBackupFailed);
      }
      return;
    }
    final merged = await live.sync.pullAndMerge(progress);
    if (merged != null) {
      onProgressChanged(merged);
    } else {
      await live.sync.flushNow(progress);
    }
    if (context.mounted) {
      SplashToast.show(context, title: l10n.cloudBackupSuccess);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final t = context.tokens;
    final l10n = context.l10n;
    return Material(
      color: t.surface,
      borderRadius: BorderRadius.circular(t.radiusMd),
      child: Padding(
        padding: EdgeInsets.all(compact ? t.space2 : t.space3),
        child: Row(
          children: [
            Icon(Icons.cloud_upload_outlined, color: t.azureDeep, size: 28),
            SizedBox(width: t.space2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.cloudBackupTitle, style: t.label),
                  Text(
                    l10n.cloudBackupSubtitle,
                    style: t.caption.copyWith(color: t.inkSoft),
                  ),
                ],
              ),
            ),
            SplashButton(
              onPressed: () => _signIn(context),
              size: SplashButtonSize.s,
              child: Text(l10n.cloudBackupCta),
            ),
            SplashIconButton(
              icon: Icons.close,
              tooltip: l10n.cancel,
              onPressed: () => onProgressChanged(
                progress.copyWith(cloudBackupDismissed: true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
