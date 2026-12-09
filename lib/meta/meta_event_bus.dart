import '../models/game_models.dart';
import 'mission_models.dart';

/// Lightweight in-app events that advance mission counters.
enum MetaEventType {
  bullseye,
  stageClearLowMess,
  blitzPlayed,
  comboReached,
  coinRing,
  winNoSupplies,
  stageClear,
  starsEarned,
}

class MetaEvent {
  const MetaEvent(this.type, {this.amount = 1});
  final MetaEventType type;
  final int amount;
}

/// Applies [MetaEvent]s onto daily + weekly mission lists.
class MetaEventBus {
  MetaEventBus._();

  static List<MetaEvent> eventsFromLevelResult(
    LevelResult result, {
    required GameMode mode,
    required bool usedSupplies,
  }) {
    final events = <MetaEvent>[
      MetaEvent(MetaEventType.bullseye, amount: result.bullseyeHits),
      MetaEvent(
        MetaEventType.coinRing,
        amount: result.coinRingsCollected > 0
            ? result.coinRingsCollected
            : (result.coinsEarned > 0
                ? (result.coinsEarned ~/ 6).clamp(0, 20)
                : 0),
      ),
      if (result.maxCombo > 0)
        MetaEvent(MetaEventType.comboReached, amount: result.maxCombo),
      MetaEvent(MetaEventType.stageClear),
      MetaEvent(MetaEventType.starsEarned, amount: result.stars),
      if (result.messPercent <= 0.20)
        const MetaEvent(MetaEventType.stageClearLowMess),
      if (!usedSupplies && result.stars > 0)
        const MetaEvent(MetaEventType.winNoSupplies),
      if (mode == GameMode.blitz) const MetaEvent(MetaEventType.blitzPlayed),
    ];
    return [
      for (final e in events)
        if (e.amount > 0) e,
    ];
  }

  static List<MissionInstance> applyEvents(
    List<MissionInstance> missions,
    List<MetaEvent> events,
  ) {
    if (events.isEmpty || missions.isEmpty) return missions;
    return [
      for (final m in missions) _applyOne(m, events),
    ];
  }

  static MissionInstance _applyOne(
    MissionInstance m,
    List<MetaEvent> events,
  ) {
    if (m.claimed || m.complete) return m;
    var p = m.progress;
    for (final e in events) {
      switch (m.kind) {
        case MissionKind.bullseyes:
          if (e.type == MetaEventType.bullseye) p += e.amount;
        case MissionKind.clearLowMess:
          if (e.type == MetaEventType.stageClearLowMess) p += e.amount;
        case MissionKind.playBlitz:
          if (e.type == MetaEventType.blitzPlayed) p += e.amount;
        case MissionKind.reachCombo:
          if (e.type == MetaEventType.comboReached) {
            p = p > e.amount ? p : e.amount;
          }
        case MissionKind.collectRings:
          if (e.type == MetaEventType.coinRing) p += e.amount;
        case MissionKind.winNoSupplies:
          if (e.type == MetaEventType.winNoSupplies) p += e.amount;
        case MissionKind.clearStages:
          if (e.type == MetaEventType.stageClear) p += e.amount;
        case MissionKind.earnStars:
          if (e.type == MetaEventType.starsEarned) p += e.amount;
      }
    }
    if (p > m.target) p = m.target;
    return p == m.progress ? m : m.copyWith(progress: p);
  }
}
