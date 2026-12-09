import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/services/progress_codec.dart';

/// Minimal legacy-shaped v3 JSON (pre–live-services / pre-IAP fields).
const _legacyV3Fixture = r'''
{
  "highestUnlockedLevel": 7,
  "starsByLevel": {"1": 3, "2": 2, "3": 1},
  "bestAccuracyByLevel": {"1": 0.9},
  "endlessBestScore": 120,
  "endlessBestStreak": 4,
  "totalFlushes": 12,
  "coins": 88,
  "supplies": {"extra_time": 1, "reserve_tank": 1},
  "sfxEnabled": true,
  "hapticsEnabled": true,
  "toggleFlowMode": false,
  "autoFlowOnAim": false,
  "tiltToAim": false,
  "reducedMotion": false,
  "showTrajectoryHint": false,
  "selectedTheme": "auto",
  "blitzBestCount": 2,
  "unlockedHats": ["default"],
  "unlockedStreams": ["classic"],
  "unlockedPets": ["none"],
  "unlockedThemes": ["auto", "sunny", "spa", "pastel", "moonlight"],
  "earnedAchievements": ["sniper"],
  "analyticsConsent": false
}
''';

void main() {
  group('ProgressCodec v3 migration', () {
    test('legacy fixture loads with safe defaults for new keys', () {
      final p = ProgressCodec.tryDecode(_legacyV3Fixture);
      expect(p, isNotNull);
      expect(p!.highestUnlockedLevel, 7);
      expect(p.coins, 88);
      expect(p.starsByLevel[1], 3);
      expect(p.removeAds, isFalse);
      expect(p.updatedAtMs, 0);
      expect(p.cloudBackupDismissed, isFalse);
      expect(p.dailyBestScore, 0);
      expect(p.umpConsentStatus, 'unknown');
      expect(p.starterPackPurchased, isFalse);
      expect(p.analyticsConsent, isFalse);
    });

    test('round-trip preserves campaign progress', () {
      final p = ProgressCodec.tryDecode(_legacyV3Fixture)!;
      final again = ProgressCodec.tryDecode(ProgressCodec.encode(p))!;
      expect(again.highestUnlockedLevel, p.highestUnlockedLevel);
      expect(again.coins, p.coins);
      expect(again.starsByLevel, p.starsByLevel);
      expect(again.endlessBestScore, p.endlessBestScore);
    });

    test('unknown keys in JSON are ignored', () {
      final map = jsonDecode(_legacyV3Fixture) as Map<String, dynamic>;
      map['futureWidgetFlag'] = true;
      map['totallyUnknown'] = {'nested': 1};
      final p = ProgressCodec.fromMap(map);
      expect(p.highestUnlockedLevel, 7);
    });
  });
}
