import 'package:splash_arcade/l10n/app_localizations.dart';

import '../../models/game_models.dart';

/// Localized tip for a failed attempt, keyed by [FailReason] and stage gadgets.
String failTipFor({
  required AppLocalizations l10n,
  required FailReason reason,
  LevelConfig? level,
  int? blitzCleared,
}) {
  final gadget = _gadgetTip(l10n, reason, level);
  if (gadget != null) return gadget;

  return switch (reason) {
    FailReason.patienceOut => l10n.resultTipPatience,
    FailReason.messOverflow => l10n.resultTipMess,
    FailReason.bladderEmpty => l10n.resultTipTank,
    FailReason.wokeSleeper => l10n.resultTipNoise,
    FailReason.blitzTimeUp => blitzCleared != null
        ? l10n.failClockExpiredBodyBlitz(blitzCleared)
        : l10n.resultTipBlitz,
    FailReason.none => l10n.failOopsBody,
  };
}

/// Short fail label for the loss panel headline chip.
String failCauseLabel(AppLocalizations l10n, FailReason reason) =>
    switch (reason) {
      FailReason.patienceOut => l10n.resultCausePatience,
      FailReason.messOverflow => l10n.resultCauseMess,
      FailReason.bladderEmpty => l10n.resultCauseTank,
      FailReason.wokeSleeper => l10n.resultCauseNoise,
      FailReason.blitzTimeUp => l10n.resultCauseTime,
      FailReason.none => l10n.failOopsTitle,
    };

String? _gadgetTip(
  AppLocalizations l10n,
  FailReason reason,
  LevelConfig? level,
) {
  if (level == null) return null;

  if (reason == FailReason.messOverflow) {
    if (level.spongePad != null) return l10n.resultTipMessSponge;
    if (level.bumpers.isNotEmpty) return l10n.resultTipMessBumper;
  }

  if (reason == FailReason.bladderEmpty) {
    if (level.portals.isNotEmpty) return l10n.resultTipTankPortals;
    if (level.deflectors.isNotEmpty) return l10n.resultTipTankMirrors;
    if (level.iceBlocks.isNotEmpty) return l10n.resultTipTankIce;
    if (level.movingBlocker != null) return l10n.resultTipTankBlocker;
  }

  if (reason == FailReason.wokeSleeper && level.airVents.isNotEmpty) {
    return l10n.resultTipNoiseVent;
  }

  if ((level.isSensorBoss || level.isCarouselBoss) &&
      reason != FailReason.none) {
    return l10n.resultTipBoss;
  }

  return null;
}
