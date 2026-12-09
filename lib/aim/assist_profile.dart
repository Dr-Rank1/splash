import '../models/game_models.dart';

/// Gentle "Relaxed play" modifiers applied via a [LevelConfig] copy only.
class AssistProfile {
  const AssistProfile({
    this.patienceDrainScale = 0.5,
    this.targetHalfWidthScale = 1.15,
    this.maxMessDropsScale = 1.25,
    this.maxStars = 2,
  });

  final double patienceDrainScale;
  final double targetHalfWidthScale;
  final double maxMessDropsScale;
  final int maxStars;

  static const AssistProfile relaxed = AssistProfile();

  /// Returns a copied level with assist tunables; does not touch engine constants.
  LevelConfig applyTo(LevelConfig base) {
    return base.copyWith(
      patienceDrainPerSec: base.patienceDrainPerSec * patienceDrainScale,
      bowlHalfWidth: base.bowlHalfWidth * targetHalfWidthScale,
      maxMessDrops: (base.maxMessDrops * maxMessDropsScale).round(),
      secondaryTargetHalfWidth:
          base.secondaryTargetHalfWidth * targetHalfWidthScale,
    );
  }

  /// Caps earned stars while assist is active.
  int capStars(int stars) => stars.clamp(0, maxStars);
}

/// Stages where the ballistic hint solver is unreliable.
bool hintSolverBlocked(LevelConfig level) {
  if (level.portals.isNotEmpty) return true;
  if (level.deflectors.any((d) => d.isMirror)) return true;
  if (level.iceBlocks.isNotEmpty) return true;
  if (level.gravityOrbs.isNotEmpty) return true; // vortex-like
  if (level.airVents.isNotEmpty) return true;
  return false;
}

/// Hint arc source for a stage, or null when the Hint chip should stay hidden.
enum HintArcSource { solver, savedBest }

class HintArcDecision {
  const HintArcDecision({required this.source, this.savedArc});

  final HintArcSource source;
  final List<List<double>>? savedArc;
}

/// Chooses solver vs saved best-arc fallback for the paid hint.
HintArcDecision? decideHintArc({
  required LevelConfig level,
  List<List<double>>? savedBestArc,
}) {
  if (!hintSolverBlocked(level)) {
    return const HintArcDecision(source: HintArcSource.solver);
  }
  if (savedBestArc != null && savedBestArc.length >= 2) {
    return HintArcDecision(
      source: HintArcSource.savedBest,
      savedArc: savedBestArc,
    );
  }
  return null;
}
