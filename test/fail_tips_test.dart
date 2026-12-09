import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/data/levels.dart';
import 'package:splash_arcade/l10n/app_localizations_en.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/widgets/result/fail_tips.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('fail tips key by FailReason', () {
    expect(
      failTipFor(l10n: l10n, reason: FailReason.patienceOut),
      l10n.resultTipPatience,
    );
    expect(
      failTipFor(l10n: l10n, reason: FailReason.messOverflow),
      l10n.resultTipMess,
    );
    expect(
      failTipFor(l10n: l10n, reason: FailReason.bladderEmpty),
      l10n.resultTipTank,
    );
    expect(
      failTipFor(l10n: l10n, reason: FailReason.wokeSleeper),
      l10n.resultTipNoise,
    );
  });

  test('gadget-aware tip prefers sponge on mess overflow', () {
    final level = LevelCatalog.forCampaignIndex(1).copyWith();
    // Use a real catalog stage that has a sponge when available; otherwise skip.
    LevelConfig? withSponge;
    for (final lv in LevelCatalog.allCampaignAndPuzzles) {
      if (lv.spongePad != null) {
        withSponge = lv;
        break;
      }
    }
    if (withSponge == null) return;
    expect(
      failTipFor(
        l10n: l10n,
        reason: FailReason.messOverflow,
        level: withSponge,
      ),
      l10n.resultTipMessSponge,
    );
    expect(level.index, greaterThan(0));
  });
}
