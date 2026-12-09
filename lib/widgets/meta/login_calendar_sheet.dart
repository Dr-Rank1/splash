import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../data/economy_config.dart';
import '../../l10n/l10n_ext.dart';
import '../../meta/day_clock.dart';
import '../../meta/login_calendar.dart';
import '../../meta/meta_progress.dart';
import '../../models/game_models.dart';
import '../../services/sound_service.dart';
import '../../ui/ui.dart';

Future<void> showLoginCalendarSheet({
  required BuildContext context,
  required PlayerProgress progress,
  required ValueChanged<PlayerProgress> onProgressChanged,
  required SoundService soundService,
}) {
  return showSplashBottomSheet<void>(
    context: context,
    builder: (ctx) => LoginCalendarSheet(
      progress: progress,
      onProgressChanged: onProgressChanged,
      soundService: soundService,
    ),
  );
}

/// 7-day login calendar with claim animation and freeze purchase.
class LoginCalendarSheet extends StatefulWidget {
  const LoginCalendarSheet({
    super.key,
    required this.progress,
    required this.onProgressChanged,
    required this.soundService,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final SoundService soundService;

  @override
  State<LoginCalendarSheet> createState() => _LoginCalendarSheetState();
}

class _LoginCalendarSheetState extends State<LoginCalendarSheet> {
  late PlayerProgress _progress;
  bool _justClaimed = false;

  @override
  void initState() {
    super.initState();
    _progress = widget.progress;
  }

  LoginClaimResult get _preview => LoginCalendar.preview(
        lastClaimDayKey: _progress.loginLastClaimDayKey,
        todayKey: DayClock.dayKey(),
        cycleIndex: _progress.loginCycleIndex,
        streak: _progress.loginStreak,
        freezeCharges: _progress.loginFreezeCharges,
      );

  void _claim() {
    final next = MetaProgress.claimLogin(_progress);
    if (next == null) return;
    widget.soundService.playUiTap();
    setState(() {
      _progress = next;
      _justClaimed = true;
    });
    widget.onProgressChanged(next);
  }

  void _buyFreeze() {
    final next = MetaProgress.buyFreeze(_progress);
    if (next == null) {
      SplashToast.show(context, title: context.l10n.metaRerollNeedCoins);
      return;
    }
    widget.soundService.playUiTap();
    setState(() => _progress = next);
    widget.onProgressChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final preview = _preview;
    final claimedToday = preview.alreadyClaimed;
    final activeIndex = claimedToday
        ? _progress.loginCycleIndex
        : preview.dayIndex;

    return Padding(
      padding: EdgeInsets.fromLTRB(t.space4, t.space2, t.space4, t.space4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.metaLoginTitle, style: t.h2.copyWith(color: t.ink)),
          SizedBox(height: t.space1),
          Text(
            l10n.metaLoginStreak(_progress.loginStreak),
            style: t.caption.copyWith(color: t.inkSoft),
          ),
          SizedBox(height: t.space3),
          Row(
            children: [
              for (var i = 0; i < EconomyConfig.loginCycleDays; i++) ...[
                if (i > 0) SizedBox(width: t.space1),
                Expanded(
                  child: _DayCell(
                    day: i + 1,
                    coins: EconomyConfig.loginDayCoins[i],
                    claimed: claimedToday
                        ? i <= _progress.loginCycleIndex
                        : i < activeIndex,
                    today: i == activeIndex,
                    epic: i == EconomyConfig.loginCycleDays - 1,
                    celebrate: _justClaimed && i == activeIndex,
                    reducedMotion: _progress.reducedMotion,
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: t.space3),
          Text(
            l10n.metaLoginFreeze(_progress.loginFreezeCharges),
            style: t.caption.copyWith(color: t.inkSoft),
          ),
          SizedBox(height: t.space2),
          Row(
            children: [
              Expanded(
                child: SplashButton(
                  expanded: true,
                  onPressed: claimedToday ? null : _claim,
                  child: Text(
                    claimedToday ? l10n.metaClaimed : l10n.metaClaimLogin,
                  ),
                ),
              ),
              SizedBox(width: t.space2),
              SplashButton(
                variant: SplashButtonVariant.secondary,
                onPressed: _buyFreeze,
                child: Text(
                  l10n.metaBuyFreeze(EconomyConfig.loginFreezePurchaseCost),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.coins,
    required this.claimed,
    required this.today,
    required this.epic,
    required this.celebrate,
    required this.reducedMotion,
  });

  final int day;
  final int coins;
  final bool claimed;
  final bool today;
  final bool epic;
  final bool celebrate;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget child = AnimatedContainer(
      duration: Duration(milliseconds: reducedMotion ? 0 : 280),
      padding: EdgeInsets.symmetric(vertical: t.space2),
      decoration: BoxDecoration(
        color: claimed
            ? t.mint.withValues(alpha: 0.18)
            : today
                ? t.azure.withValues(alpha: 0.16)
                : t.glass,
        borderRadius: BorderRadius.circular(t.radiusSm),
        border: Border.all(
          color: epic ? t.gold : (today ? t.azure : t.glassBorder),
          width: today || epic ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(day.toString(), style: t.caption.copyWith(color: t.inkSoft)),
          SizedBox(height: t.space1),
          Icon(
            claimed
                ? Icons.check_circle_rounded
                : (epic ? Icons.card_giftcard_rounded : Icons.monetization_on),
            size: 18,
            color: claimed ? t.mint : (epic ? t.goldDeep : t.gold),
          ),
          SizedBox(height: t.space1),
          Text(
            '+$coins',
            style: t.caption.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
    if (celebrate && !reducedMotion) {
      child = child
          .animate()
          .scale(
            begin: const Offset(0.85, 0.85),
            end: const Offset(1, 1),
            duration: 360.ms,
            curve: Curves.easeOutBack,
          )
          .fadeIn(duration: 200.ms);
    }
    return child;
  }
}
