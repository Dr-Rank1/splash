import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../challenge/challenge_codec.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../services/share_service.dart';
import '../../ui/ui.dart';

/// Logical size of the branded share card; capture at pixelRatio 3 → 1080×1080.
const Size kShareCardLogicalSize = Size(360, 360);

/// Branded 1080×1080-ready result card for WhatsApp / Status shares.
class ResultShareCard extends StatelessWidget {
  const ResultShareCard({
    super.key,
    required this.result,
    required this.stageTitle,
    this.characterColor,
  });

  final LevelResult result;
  final String stageTitle;
  final Color? characterColor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final accent = characterColor ?? t.azure;

    return SizedBox(
      width: kShareCardLogicalSize.width,
      height: kShareCardLogicalSize.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              t.azureDeep,
              t.azure,
              Color.lerp(t.aqua, t.gold, 0.35)!,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.appTitle,
                textAlign: TextAlign.center,
                style: t.display.copyWith(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
              ),
              Text(
                stageTitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.title.copyWith(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 18,
                ),
              ),
              const Spacer(flex: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final on = i < result.stars;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      on ? Icons.star_rounded : Icons.star_border_rounded,
                      size: 40,
                      color: on ? t.gold : Colors.white54,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              Text(
                '${result.score}',
                textAlign: TextAlign.center,
                style: t.display.copyWith(
                  color: Colors.white,
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                ),
              ),
              Text(
                '${context.l10n.accuracy} ${(result.accuracy * 100).round()}%',
                textAlign: TextAlign.center,
                style: t.title.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const Spacer(flex: 2),
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const Icon(
                      Icons.face_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.l10n.shareClearedLevel(
                        result.levelIndex,
                        (result.accuracy * 100).round(),
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: t.body.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Off-screen share card + capture helper used by the win ceremony.
class ShareCardCapture extends StatelessWidget {
  const ShareCardCapture({
    super.key,
    required this.boundaryKey,
    required this.result,
    required this.stageTitle,
  });

  final GlobalKey boundaryKey;
  final LevelResult result;
  final String stageTitle;

  @override
  Widget build(BuildContext context) {
    // Zero-size host so scroll/column parents stay bounded; OverflowBox
    // paints the 360×360 card for RepaintBoundary capture (×3 → 1080).
    return IgnorePointer(
      child: SizedBox(
        width: 0,
        height: 0,
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: kShareCardLogicalSize.width,
          maxWidth: kShareCardLogicalSize.width,
          minHeight: kShareCardLogicalSize.height,
          maxHeight: kShareCardLogicalSize.height,
          child: Opacity(
            opacity: 0.01,
            child: RepaintBoundary(
              key: boundaryKey,
              child: ResultShareCard(
                result: result,
                stageTitle: stageTitle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Capture the branded card as PNG (1080×1080) and share; text fallback on failure.
Future<void> shareResultCard({
  required BuildContext context,
  required GlobalKey boundaryKey,
  required LevelResult result,
}) async {
  final l10n = context.l10n;
  final pct = (result.accuracy * 100).round();
  try {
    final boundary =
        boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      await ShareService.shareText(l10n.shareClearedLevelFallback(result.levelIndex, pct));
      return;
    }
    final img = await boundary.toImage(pixelRatio: 3.0);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    if (data != null) {
      final ok = await ShareService.sharePng(
        data.buffer.asUint8List(),
        l10n.shareClearedLevel(result.levelIndex, pct),
      );
      if (ok) return;
    }
  } catch (_) {
    // Fall through to text share.
  }
  await ShareService.shareText(
    l10n.shareClearedLevelFallback(result.levelIndex, pct),
  );
}

/// Share a Challenge-a-Friend code with the postcard image (WhatsApp-friendly).
Future<void> shareChallengeCard({
  required BuildContext context,
  required GlobalKey boundaryKey,
  required LevelResult result,
  required ChallengeInvite invite,
}) async {
  final code = invite.encode();
  final pct = (result.accuracy * 100).round();
  final caption =
      'Beat my Splash! run — ${invite.displayName} · '
      'Lv.${invite.levelIndex} · $pct% · ${invite.timeSec.toStringAsFixed(1)}s\n'
      'Paste this code in Splash! → Challenge:\n$code';
  try {
    final boundary =
        boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary != null) {
      final img = await boundary.toImage(pixelRatio: 3.0);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      if (data != null) {
        final ok = await ShareService.sharePng(
          data.buffer.asUint8List(),
          caption,
        );
        if (ok) return;
      }
    }
  } catch (_) {
    // Fall through.
  }
  await ShareService.shareText(caption);
}
