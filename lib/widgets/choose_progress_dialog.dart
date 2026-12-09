import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../ui/ui.dart';

/// Heavy-divergence picker: keep this device or take the cloud save.
Future<bool?> showChooseProgressDialog({
  required BuildContext context,
  required PlayerProgress local,
  required PlayerProgress remote,
}) {
  final l10n = context.l10n;
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final t = ctx.tokens;
      return AlertDialog(
        title: Text(l10n.chooseProgressTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.chooseProgressBody, style: t.body),
            SizedBox(height: t.space3),
            Text(
              l10n.chooseProgressLocalSummary(
                local.highestUnlockedLevel,
                local.totalStars,
                local.coins,
              ),
              style: t.caption,
            ),
            SizedBox(height: t.space2),
            Text(
              l10n.chooseProgressCloudSummary(
                remote.highestUnlockedLevel,
                remote.totalStars,
                remote.coins,
              ),
              style: t.caption,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.chooseProgressKeepLocal),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.chooseProgressTakeCloud),
          ),
        ],
      );
    },
  );
}
