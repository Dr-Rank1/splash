import 'package:flutter/material.dart';

import '../../models/game_models.dart';
import '../../services/ad_service.dart';
import '../../services/sound_service.dart';
import '../locker_screen.dart';
import '../shop_screen.dart';
import '../shop/shop_tabs.dart';

export '../../widgets/shop/scratch_prize.dart';

/// Opens the full-screen Shop.
Future<void> openHomeSupplyBag({
  required BuildContext context,
  required PlayerProgress progress,
  required SoundService soundService,
  required ValueChanged<PlayerProgress> onProgressChanged,
  AdService? adService,
  ShopRailTab initialTab = ShopRailTab.featured,
}) {
  soundService.playUiTap();
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => ShopScreen(
        progress: progress,
        onProgressChanged: onProgressChanged,
        soundService: soundService,
        adService: adService,
        initialTab: initialTab,
      ),
    ),
  );
}

/// Opens the Locker (owned cosmetics, loadouts, theme cycle).
Future<void> openHomeLocker({
  required BuildContext context,
  required PlayerProgress progress,
  required SoundService soundService,
  required ValueChanged<PlayerProgress> onProgressChanged,
}) {
  soundService.playUiTap();
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => LockerScreen(
        progress: progress,
        onProgressChanged: onProgressChanged,
        soundService: soundService,
      ),
    ),
  );
}
