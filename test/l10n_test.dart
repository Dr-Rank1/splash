import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';
import 'package:splash_arcade/l10n/l10n_ext.dart';
import 'package:splash_arcade/models/game_models.dart';

void main() {
  late Map<String, dynamic> enArb;
  late Map<String, dynamic> swArb;

  setUpAll(() {
    enArb = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    swArb = jsonDecode(
      File('lib/l10n/app_sw.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
  });

  Set<String> messageKeys(Map<String, dynamic> arb) => arb.keys
      .where((k) => !k.startsWith('@') && k != '@@locale')
      .toSet();

  Set<String> placeholdersOf(Map<String, dynamic> arb, String key) {
    final meta = arb['@$key'];
    if (meta is! Map) return {};
    final placeholders = meta['placeholders'];
    if (placeholders is! Map) return {};
    return placeholders.keys.cast<String>().toSet();
  }

  test('en and sw ARBs have identical message keys', () {
    final enKeys = messageKeys(enArb);
    final swKeys = messageKeys(swArb);
    expect(enKeys.difference(swKeys), isEmpty,
        reason: 'Missing in sw: ${enKeys.difference(swKeys)}');
    expect(swKeys.difference(enKeys), isEmpty,
        reason: 'Missing in en: ${swKeys.difference(enKeys)}');
  });

  test('en and sw ARBs have identical placeholders per key', () {
    for (final key in messageKeys(enArb)) {
      expect(
        placeholdersOf(swArb, key),
        placeholdersOf(enArb, key),
        reason: 'Placeholder mismatch for $key',
      );
    }
  });

  test('no ARB message value is empty', () {
    for (final map in [enArb, swArb]) {
      for (final entry in map.entries) {
        if (entry.key.startsWith('@')) continue;
        if (entry.value is String) {
          expect(
            (entry.value as String).trim(),
            isNotEmpty,
            reason: 'Empty value for ${entry.key}',
          );
        }
      }
    }
  });

  test('AppLocalizations loads en and sw with shared getters', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final sw = lookupAppLocalizations(const Locale('sw'));
    expect(en.appTitle, 'Splash!');
    expect(sw.appTitle, 'Splash!');
    expect(en.play, isNotEmpty);
    expect(sw.play, isNotEmpty);
    expect(en.level_1_title, isNotEmpty);
    expect(sw.level_1_title, isNotEmpty);
    expect(en.callout(CalloutId.bankBullseye), isNotEmpty);
    expect(sw.callout(CalloutId.bankBullseye), isNotEmpty);
    expect(en.levelTitle(1), en.level_1_title);
    expect(sw.supplyTitle(SupplyKind.extraTime), isNotEmpty);
  });
}
