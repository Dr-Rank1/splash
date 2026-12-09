import 'dart:convert';

/// Versioned Challenge-a-Friend payload (`SPLASHC1:` + URL-safe Base64 JSON).
class ChallengeInvite {
  const ChallengeInvite({
    required this.mode,
    required this.levelIndex,
    required this.seed,
    required this.score,
    required this.timeSec,
    required this.accuracy,
    required this.displayName,
    this.version = schemaVersion,
  });

  static const String prefix = 'SPLASHC1:';
  static const int schemaVersion = 1;
  static const int maxNameLen = 24;

  final String mode;
  final int levelIndex;
  final int seed;
  final int score;
  final double timeSec;
  final double accuracy;
  final String displayName;
  final int version;

  Map<String, dynamic> toJson() => {
        'v': version,
        'mode': mode,
        'level': levelIndex,
        'seed': seed,
        'score': score,
        'time': double.parse(timeSec.toStringAsFixed(2)),
        'acc': double.parse(accuracy.toStringAsFixed(3)),
        'name': displayName,
      };

  String encode() {
    final bytes = utf8.encode(jsonEncode(toJson()));
    return '$prefix${base64UrlEncode(bytes)}';
  }

  /// Decode with clamps; returns null + [error] via [ChallengeDecodeResult].
  static ChallengeDecodeResult decode(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const ChallengeDecodeResult.err('Paste a challenge code to begin.');
    }
    if (!trimmed.startsWith(prefix)) {
      // Friendly unknown / wrong format.
      if (trimmed.startsWith('SPLASHC') && !trimmed.startsWith(prefix)) {
        return const ChallengeDecodeResult.err(
          'This challenge code is from a newer Splash! version. Update the app to play it.',
        );
      }
      return const ChallengeDecodeResult.err(
        'That doesn’t look like a Splash! challenge code.',
      );
    }
    try {
      final b64 = trimmed.substring(prefix.length);
      final map =
          jsonDecode(utf8.decode(base64Url.decode(b64))) as Map<String, dynamic>;
      final v = (map['v'] as num?)?.toInt() ?? 0;
      if (v != schemaVersion) {
        return const ChallengeDecodeResult.err(
          'This challenge code is from a newer Splash! version. Update the app to play it.',
        );
      }
      final mode = (map['mode'] as String?)?.trim() ?? '';
      if (!_allowedModes.contains(mode)) {
        return const ChallengeDecodeResult.err(
          'This challenge uses an unsupported game mode.',
        );
      }
      final name = _sanitizeName(map['name'] as String?);
      return ChallengeDecodeResult.ok(
        ChallengeInvite(
          mode: mode,
          levelIndex: ((map['level'] as num?)?.toInt() ?? 1).clamp(1, 999),
          seed: ((map['seed'] as num?)?.toInt() ?? 1) & 0x7fffffff,
          score: ((map['score'] as num?)?.toInt() ?? 0).clamp(0, 9999999),
          timeSec: ((map['time'] as num?)?.toDouble() ?? 0).clamp(0, 600),
          accuracy: ((map['acc'] as num?)?.toDouble() ?? 0).clamp(0, 1),
          displayName: name,
          version: v,
        ),
      );
    } catch (_) {
      return const ChallengeDecodeResult.err(
        'That challenge code looks damaged. Ask your friend to send it again.',
      );
    }
  }

  static const _allowedModes = {
    'daily',
    'endless',
    'stage',
    'timeAttack',
  };

  static String _sanitizeName(String? raw) {
    final cleaned = (raw ?? 'Friend')
        .replaceAll(RegExp(r'[^\w\s\-.]'), '')
        .trim();
    if (cleaned.isEmpty) return 'Friend';
    return cleaned.length > maxNameLen
        ? cleaned.substring(0, maxNameLen)
        : cleaned;
  }
}

class ChallengeDecodeResult {
  const ChallengeDecodeResult._({this.invite, this.error});
  const ChallengeDecodeResult.ok(ChallengeInvite invite)
      : this._(invite: invite);
  const ChallengeDecodeResult.err(String error) : this._(error: error);

  final ChallengeInvite? invite;
  final String? error;
  bool get isOk => invite != null;
}

/// Local history entry (last 20 kept in PlayerProgress).
class ChallengeHistoryEntry {
  const ChallengeHistoryEntry({
    required this.invite,
    required this.myScore,
    required this.myTimeSec,
    required this.myAccuracy,
    required this.playedAtMs,
    this.iWon = false,
  });

  final ChallengeInvite invite;
  final int myScore;
  final double myTimeSec;
  final double myAccuracy;
  final int playedAtMs;
  final bool iWon;

  Map<String, dynamic> toJson() => {
        'invite': invite.toJson(),
        'myScore': myScore,
        'myTime': myTimeSec,
        'myAcc': myAccuracy,
        'at': playedAtMs,
        'won': iWon,
      };

  static ChallengeHistoryEntry? fromJson(Map<String, dynamic>? map) {
    if (map == null) return null;
    final invMap = map['invite'];
    if (invMap is! Map<String, dynamic>) return null;
    final decoded = ChallengeInvite.decode(
      ChallengeInvite(
        mode: (invMap['mode'] as String?) ?? 'stage',
        levelIndex: (invMap['level'] as num?)?.toInt() ?? 1,
        seed: (invMap['seed'] as num?)?.toInt() ?? 1,
        score: (invMap['score'] as num?)?.toInt() ?? 0,
        timeSec: (invMap['time'] as num?)?.toDouble() ?? 0,
        accuracy: (invMap['acc'] as num?)?.toDouble() ?? 0,
        displayName: (invMap['name'] as String?) ?? 'Friend',
        version: (invMap['v'] as num?)?.toInt() ?? 1,
      ).encode(),
    );
    if (!decoded.isOk) return null;
    return ChallengeHistoryEntry(
      invite: decoded.invite!,
      myScore: ((map['myScore'] as num?)?.toInt() ?? 0).clamp(0, 9999999),
      myTimeSec: ((map['myTime'] as num?)?.toDouble() ?? 0).clamp(0, 600),
      myAccuracy: ((map['myAcc'] as num?)?.toDouble() ?? 0).clamp(0, 1),
      playedAtMs: ((map['at'] as num?)?.toInt() ?? 0).clamp(0, 4102444800000),
      iWon: map['won'] == true,
    );
  }

  static const maxKept = 20;

  static List<ChallengeHistoryEntry> push(
    List<ChallengeHistoryEntry> current,
    ChallengeHistoryEntry entry,
  ) {
    return [entry, ...current].take(maxKept).toList(growable: false);
  }
}
