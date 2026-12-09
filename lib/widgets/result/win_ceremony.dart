import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../challenge/challenge_codec.dart';
import '../../data/levels.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';
import 'bonus_wheel.dart';
import 'bonus_wheel_prize.dart';
import 'ceremony_sequence.dart';
import 'ceremony_shell.dart';
import 'share_card.dart';
import '../meta/result_xp_bar.dart';
import 'win_actions.dart';
import 'win_fx.dart';
import 'win_headline.dart';
import 'win_stats.dart';

/// Animated win reward ceremony with optional Bonus spin and share.
class WinCeremonyPanel extends StatefulWidget {
  const WinCeremonyPanel({
    super.key,
    required this.result,
    required this.mode,
    required this.hasNextLevel,
    required this.coins,
    required this.reducedMotion,
    required this.onRetry,
    required this.onNext,
    required this.onMenu,
    this.onClaimMopBonus,
    this.onClaimBonusWheelPrize,
    this.onUnlockBonusWheelAd,
    this.onDoubleCoinsAd,
    this.onStarPop,
    this.isNewBestAccuracy = false,
    this.isNewBestStars = false,
    this.unlockedChapterIndex,
    this.level,
    this.xpBefore = 0,
    this.xpGained = 0,
    this.challengeInviteBuilder,
    this.timeAttackMedal = 0,
  });

  final LevelResult result;
  final GameMode mode;
  final bool hasNextLevel;
  final int coins;
  final bool reducedMotion;
  final VoidCallback onRetry;
  final VoidCallback onNext;
  final VoidCallback onMenu;
  final VoidCallback? onClaimMopBonus;
  final ValueChanged<BonusWheelPrize>? onClaimBonusWheelPrize;
  final Future<bool> Function()? onUnlockBonusWheelAd;
  final Future<bool> Function()? onDoubleCoinsAd;
  final ValueChanged<int>? onStarPop;
  final bool isNewBestAccuracy;
  final bool isNewBestStars;
  final int? unlockedChapterIndex;
  final LevelConfig? level;
  final int xpBefore;
  final int xpGained;
  final ChallengeInvite Function()? challengeInviteBuilder;
  final int timeAttackMedal;

  @override
  State<WinCeremonyPanel> createState() => _WinCeremonyPanelState();
}

class _WinCeremonyPanelState extends State<WinCeremonyPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _seq;
  final GlobalKey _shareKey = GlobalKey();
  CeremonyStage _stage = CeremonyStage.banner;
  int _starsShown = 0;
  bool _mopClaimed = false;
  double _mopProgress = 0;
  bool _wheelClaimed = false;
  bool _doubleClaimed = false;
  bool _coinFly = false;
  int _displayedCoins = 0;

  Duration get _total => widget.reducedMotion
      ? const Duration(milliseconds: 900)
      : const Duration(milliseconds: 4500);

  @override
  void initState() {
    super.initState();
    _displayedCoins = (widget.coins - widget.result.coinsEarned)
        .clamp(0, widget.coins);
    _seq = AnimationController(vsync: this, duration: _total)
      ..addListener(_onTick)
      ..forward();
  }

  void _onTick() {
    final mapped = ceremonyProgress(
      progress: _seq.value,
      earnedStars: widget.result.stars,
      reducedMotion: widget.reducedMotion,
    );
    final next = mapped.stage;
    final stars = mapped.stars;

    if (stars != _starsShown) {
      for (var i = _starsShown; i < stars; i++) {
        widget.onStarPop?.call(i);
        HapticFeedback.selectionClick();
      }
    }
    final shouldFly = next.index >= CeremonyStage.coins.index && !_coinFly;
    if (shouldFly) {
      _coinFly = true;
      _displayedCoins = widget.coins;
    }
    if (next != _stage || stars != _starsShown) {
      setState(() {
        _stage = next;
        _starsShown = stars;
      });
    }
  }

  void _skip() {
    if (_stage == CeremonyStage.done) return;
    _seq.value = 1;
    setState(() {
      _stage = CeremonyStage.done;
      _starsShown = widget.result.stars;
      _coinFly = true;
      _displayedCoins = widget.coins;
    });
  }

  Future<void> _openBonusWheel({required bool freeSpin}) async {
    if (_wheelClaimed || widget.onClaimBonusWheelPrize == null) return;
    if (!freeSpin) {
      if (widget.onUnlockBonusWheelAd == null) return;
      final ok = await widget.onUnlockBonusWheelAd!.call();
      if (!ok || !mounted) return;
    }
    final prize = await showDialog<BonusWheelPrize>(
      context: context,
      builder: (_) => const BonusWheelDialog(),
    );
    if (prize == null || !mounted) return;
    setState(() => _wheelClaimed = true);
    widget.onClaimBonusWheelPrize!(prize);
  }

  Future<void> _doubleCoins() async {
    if (_doubleClaimed || widget.onDoubleCoinsAd == null) return;
    final ok = await widget.onDoubleCoinsAd!.call();
    if (!ok || !mounted) return;
    setState(() {
      _doubleClaimed = true;
      _displayedCoins = widget.coins + widget.result.coinsEarned;
    });
  }

  @override
  void dispose() {
    _seq.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final res = widget.result;
    final stageTitle =
        widget.level?.title ?? LevelCatalog.worldLabelForLevel(res.levelIndex);
    final freeSpin = res.stars >= 3 ||
        widget.mode == GameMode.daily ||
        widget.mode == GameMode.bossRush;
    final showScore = _stage.index >= CeremonyStage.score.index;
    final showStats = _stage.index >= CeremonyStage.stats.index;
    final showAchievements = _stage.index >= CeremonyStage.achievements.index;
    final showActions = _stage == CeremonyStage.done;
    final headline = winCeremonyHeadline(
      l10n: l10n,
      mode: widget.mode,
      result: res,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _skip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ShareCardCapture(
            boundaryKey: _shareKey,
            result: res,
            stageTitle: stageTitle,
          ),
          CeremonyShell(
            glowColor: t.gold,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: CurrencyPill(
                    coins: _displayedCoins,
                    delta: _coinFly ? res.coinsEarned : null,
                  ),
                ),
                SizedBox(height: t.space2),
                Text(stageTitle,
                        textAlign: TextAlign.center,
                        style: t.h2.copyWith(color: t.ink))
                    .animate()
                    .fadeIn(duration: widget.reducedMotion ? 0.ms : 220.ms),
                Text(
                  headline,
                  textAlign: TextAlign.center,
                  style: t.body
                      .copyWith(color: t.mint, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: t.space3),
                CeremonyStarBurst(
                  shown: _starsShown,
                  earned: res.stars,
                  reducedMotion: widget.reducedMotion,
                ),
                if (showScore) ...[
                  SizedBox(height: t.space3),
                  Text(l10n.scoreLabel, style: t.caption),
                  AnimatedFlipCounter(
                    value: res.score,
                    duration: Duration(
                        milliseconds: widget.reducedMotion ? 0 : 700),
                    textStyle: t.display.copyWith(fontSize: 40, color: t.ink),
                  ),
                ],
                if (showStats) ...[
                  SizedBox(height: t.space3),
                  WinStatChips(
                    result: res,
                    visible: true,
                    reducedMotion: widget.reducedMotion,
                    isNewBestAccuracy: widget.isNewBestAccuracy,
                    isNewBestStars: widget.isNewBestStars,
                  ),
                ],
                if (widget.timeAttackMedal > 0) ...[
                  SizedBox(height: t.space2),
                  SplashBadge(
                    label: switch (widget.timeAttackMedal) {
                      3 => 'Gold · ${res.elapsedSec.toStringAsFixed(1)}s',
                      2 => 'Silver · ${res.elapsedSec.toStringAsFixed(1)}s',
                      _ => 'Bronze · ${res.elapsedSec.toStringAsFixed(1)}s',
                    },
                    kind: SplashBadgeKind.rare,
                    icon: Icons.timer_rounded,
                  ),
                ],
                if (res.partySummary != null &&
                    res.partySummary!.contains('You vs')) ...[
                  SizedBox(height: t.space2),
                  Text(
                    res.partySummary!,
                    textAlign: TextAlign.center,
                    style: t.body.copyWith(color: t.azureDeep),
                  ),
                ],
                ResultXpBarSlot(
                  child: ResultXpBar(
                    xpBefore: widget.xpBefore,
                    xpGained: widget.xpGained,
                    reducedMotion: widget.reducedMotion,
                  ),
                ),
                if (_coinFly) CoinShower(active: !widget.reducedMotion),
                if (showAchievements &&
                    res.newlyUnlockedAchievements.isNotEmpty) ...[
                  SizedBox(height: t.space3),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final a in res.newlyUnlockedAchievements)
                        SplashBadge(
                          label: l10n.achievementChipCoins(
                            l10n.achievementTitle(a),
                            a.rewardCoins,
                          ),
                          kind: SplashBadgeKind.rare,
                          icon: Icons.verified_rounded,
                        )
                            .animate()
                            .slideX(begin: 0.3, end: 0, duration: 280.ms)
                            .fadeIn(),
                    ],
                  ),
                ],
                if (widget.unlockedChapterIndex != null) ...[
                  SizedBox(height: t.space3),
                  ChapterUnlockedCard(
                    chapterTitle: LevelCatalog
                        .chapterTitles[widget.unlockedChapterIndex!],
                  ),
                ],
                if (res.messHits >= 8 &&
                    !_mopClaimed &&
                    widget.onClaimMopBonus != null) ...[
                  SizedBox(height: t.space2),
                  MopBonusStrip(
                    progress: _mopProgress,
                    onDrag: (d) {
                      setState(() {
                        _mopProgress =
                            (_mopProgress + d.abs() / 130).clamp(0.0, 1.0);
                        if (_mopProgress >= 1 && !_mopClaimed) {
                          _mopClaimed = true;
                          widget.onClaimMopBonus?.call();
                        }
                      });
                    },
                  ),
                ] else if (_mopClaimed) ...[
                  SizedBox(height: t.space2),
                  Text(l10n.floorCleanBonus,
                      style: t.caption.copyWith(color: t.mint)),
                ],
                if (showActions) ...[
                  SizedBox(height: t.space3),
                  WinActionBar(
                    result: res,
                    hasNextLevel: widget.hasNextLevel,
                    shareKey: _shareKey,
                    wheelClaimed: _wheelClaimed,
                    doubleClaimed: _doubleClaimed,
                    freeSpin: freeSpin,
                    onRetry: widget.onRetry,
                    onNext: widget.onNext,
                    onMenu: widget.onMenu,
                    onBonusSpin: () => _openBonusWheel(freeSpin: freeSpin),
                    onDoubleCoins: _doubleCoins,
                    onClaimBonusWheelPrize: widget.onClaimBonusWheelPrize,
                    onDoubleCoinsAd: widget.onDoubleCoinsAd,
                    challengeInviteBuilder: widget.challengeInviteBuilder,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
