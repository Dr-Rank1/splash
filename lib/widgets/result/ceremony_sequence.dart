/// Reveal stages for the win reward ceremony (tap skips to [done]).
enum CeremonyStage {
  banner,
  stars,
  score,
  stats,
  coins,
  achievements,
  done,
}

/// Maps a 0–1 sequence progress into stage + stars shown.
({CeremonyStage stage, int stars}) ceremonyProgress({
  required double progress,
  required int earnedStars,
  required bool reducedMotion,
}) {
  if (reducedMotion || progress >= 0.96) {
    return (stage: CeremonyStage.done, stars: earnedStars);
  }
  if (progress < 0.12) {
    return (stage: CeremonyStage.banner, stars: 0);
  }
  if (progress < 0.40) {
    final stars = (((progress - 0.12) / 0.28) * earnedStars)
        .ceil()
        .clamp(0, earnedStars);
    return (stage: CeremonyStage.stars, stars: stars);
  }
  if (progress < 0.55) {
    return (stage: CeremonyStage.score, stars: earnedStars);
  }
  if (progress < 0.72) {
    return (stage: CeremonyStage.stats, stars: earnedStars);
  }
  if (progress < 0.86) {
    return (stage: CeremonyStage.coins, stars: earnedStars);
  }
  return (stage: CeremonyStage.achievements, stars: earnedStars);
}
