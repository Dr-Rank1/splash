import 'dart:convert';

import '../data/economy_config.dart';

/// Mission goal kinds tracked via [MetaEventBus].
enum MissionKind {
  bullseyes,
  clearLowMess,
  playBlitz,
  reachCombo,
  collectRings,
  winNoSupplies,
  clearStages,
  earnStars,
}

/// A generated mission instance with live progress.
class MissionInstance {
  const MissionInstance({
    required this.id,
    required this.kind,
    required this.target,
    required this.progress,
    required this.claimed,
    required this.weekly,
    required this.rewardCoins,
  });

  final String id;
  final MissionKind kind;
  final int target;
  final int progress;
  final bool claimed;
  final bool weekly;
  final int rewardCoins;

  bool get complete => progress >= target;
  bool get claimable => complete && !claimed;
  double get fraction => target <= 0 ? 1.0 : (progress / target).clamp(0.0, 1.0);

  MissionInstance copyWith({
    int? progress,
    bool? claimed,
  }) {
    return MissionInstance(
      id: id,
      kind: kind,
      target: target,
      progress: progress ?? this.progress,
      claimed: claimed ?? this.claimed,
      weekly: weekly,
      rewardCoins: rewardCoins,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'target': target,
        'progress': progress,
        'claimed': claimed,
        'weekly': weekly,
        'rewardCoins': rewardCoins,
      };

  static MissionInstance? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final kindName = raw['kind'] as String?;
    final kind = MissionKind.values.where((k) => k.name == kindName).firstOrNull;
    if (kind == null) return null;
    return MissionInstance(
      id: raw['id'] as String? ?? '',
      kind: kind,
      target: (raw['target'] as num?)?.toInt() ?? 1,
      progress: (raw['progress'] as num?)?.toInt() ?? 0,
      claimed: raw['claimed'] as bool? ?? false,
      weekly: raw['weekly'] as bool? ?? false,
      rewardCoins: (raw['rewardCoins'] as num?)?.toInt() ??
          (raw['weekly'] as bool? ?? false
              ? EconomyConfig.missionClaimCoinsWeekly
              : EconomyConfig.missionClaimCoinsDaily),
    );
  }

  static List<MissionInstance> listFromJson(dynamic raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (MissionInstance.fromJson(item) != null) MissionInstance.fromJson(item)!,
    ];
  }

  static String encodeList(List<MissionInstance> list) =>
      jsonEncode(list.map((m) => m.toJson()).toList());
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final it = iterator;
    return it.moveNext() ? it.current : null;
  }
}
