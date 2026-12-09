/// Facial / posture mood driven by live gameplay (not engine constants).
enum CharacterMood {
  calm,
  focused,
  panic,
  joy,
  oops,
  relief,
}

/// Derives [CharacterMood] from HUD / phase signals.
///
/// Priority: relief (win) → oops (recent spill) → joy (recent bullseye) →
/// panic (low tank/patience) → focused (flowing) → calm.
CharacterMood deriveCharacterMood({
  required bool isWon,
  required bool isFlowing,
  required double tankRatio,
  required double patienceRatio,
  required bool recentSpill,
  required bool recentBullseye,
}) {
  if (isWon) return CharacterMood.relief;
  if (recentSpill) return CharacterMood.oops;
  if (recentBullseye) return CharacterMood.joy;
  if (tankRatio < 0.20 || patienceRatio < 0.20) return CharacterMood.panic;
  if (isFlowing) return CharacterMood.focused;
  return CharacterMood.calm;
}
