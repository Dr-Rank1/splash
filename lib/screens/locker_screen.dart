import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';

import '../data/cosmetic_catalog.dart';
import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../ui/ui.dart';
import 'shop/cosmetic_preview.dart';
import 'shop/shop_item_card.dart';
import 'shop/shop_tabs.dart';

/// Locker: owned cosmetics grid, loadout slots, bathroom theme cycle.
class LockerScreen extends StatefulWidget {
  const LockerScreen({
    super.key,
    required this.progress,
    required this.onProgressChanged,
    required this.soundService,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final SoundService soundService;

  @override
  State<LockerScreen> createState() => _LockerScreenState();
}

class _LockerScreenState extends State<LockerScreen> {
  late PlayerProgress _progress;
  CosmeticSubTab _sub = CosmeticSubTab.hats;
  CosmeticOffer? _selected;
  static const _loadoutSlots = 4;

  @override
  void initState() {
    super.initState();
    _progress = widget.progress;
  }

  @override
  void didUpdateWidget(covariant LockerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _progress = widget.progress;
    }
  }

  void _commit(PlayerProgress next) {
    widget.soundService.playUiTap();
    widget.onProgressChanged(next);
    setState(() => _progress = next);
  }

  List<CosmeticOffer> get _ownedOffers {
    final all = <CosmeticOffer>[];
    switch (_sub) {
      case CosmeticSubTab.hats:
        for (final h in CharacterHat.values) {
          if (_progress.unlockedHats.contains(h)) {
            all.add(CosmeticOffer(
              kind: CosmeticKind.hat,
              id: h.id,
              rarity: CosmeticCatalog.rarityForHat(h),
              hat: h,
            ));
          }
        }
      case CosmeticSubTab.streams:
        for (final s in StreamStyle.values) {
          if (_progress.unlockedStreams.contains(s)) {
            all.add(CosmeticOffer(
              kind: CosmeticKind.stream,
              id: s.id,
              rarity: CosmeticCatalog.rarityForStream(s),
              stream: s,
            ));
          }
        }
      case CosmeticSubTab.pets:
        for (final p in CompanionPet.values) {
          if (_progress.unlockedPets.contains(p)) {
            all.add(CosmeticOffer(
              kind: CosmeticKind.pet,
              id: p.id,
              rarity: CosmeticCatalog.rarityForPet(p),
              pet: p,
            ));
          }
        }
      case CosmeticSubTab.themes:
        for (final th in BathroomTheme.values) {
          if (th.isStarterFree || _progress.unlockedThemes.contains(th)) {
            all.add(CosmeticOffer(
              kind: CosmeticKind.theme,
              id: th.id,
              rarity: CosmeticCatalog.rarityForTheme(th),
              theme: th,
            ));
          }
        }
    }
    return all;
  }

  void _applyLoadout(int slot) {
    if (slot >= _progress.loadouts.length) return;
    final saved = _progress.loadouts[slot];
    _commit(_progress.copyWith(
      equippedHat: _progress.unlockedHats.contains(saved.hat)
          ? saved.hat
          : _progress.equippedHat,
      equippedStream: _progress.unlockedStreams.contains(saved.stream)
          ? saved.stream
          : _progress.equippedStream,
      equippedPet: _progress.unlockedPets.contains(saved.pet)
          ? saved.pet
          : _progress.equippedPet,
      selectedTheme: saved.theme.isStarterFree ||
              _progress.unlockedThemes.contains(saved.theme)
          ? saved.theme
          : _progress.selectedTheme,
    ));
  }

  void _saveLoadout(int slot) {
    final kit = LoadoutPreset(
      name: 'Kit ${slot + 1}',
      hat: _progress.equippedHat,
      stream: _progress.equippedStream,
      pet: _progress.equippedPet,
      theme: _progress.selectedTheme,
    );
    final next = [..._progress.loadouts];
    while (next.length <= slot) {
      next.add(kit);
    }
    next[slot] = kit;
    _commit(_progress.copyWith(loadouts: next));
  }

  void _cycleTheme() {
    final owned = BathroomTheme.values
        .where((th) =>
            th.isStarterFree || _progress.unlockedThemes.contains(th))
        .toList();
    if (owned.isEmpty) return;
    final i = owned.indexOf(_progress.selectedTheme);
    final next = owned[(i + 1) % owned.length];
    _commit(_progress.copyWith(selectedTheme: next));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final offers = _ownedOffers;

    final grid = Column(
      children: [
        SegmentedTabs(
          labels: [
            l10n.wardrobeHats,
            l10n.wardrobeStreams,
            l10n.wardrobePets,
            l10n.shopThemesTab,
          ],
          index: _sub.index,
          onChanged: (i) => setState(() => _sub = CosmeticSubTab.values[i]),
        ),
        SizedBox(height: t.space2),
        Text(l10n.lockerLoadouts, style: t.label),
        SizedBox(height: t.space1),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _loadoutSlots,
            separatorBuilder: (_, _) => SizedBox(width: t.space2),
            itemBuilder: (context, slot) {
              final saved =
                  slot < _progress.loadouts.length ? _progress.loadouts[slot] : null;
              return SplashButton(
                size: SplashButtonSize.s,
                variant: saved != null
                    ? SplashButtonVariant.primary
                    : SplashButtonVariant.secondary,
                onPressed: () {
                  if (saved != null) {
                    _applyLoadout(slot);
                  } else {
                    _saveLoadout(slot);
                  }
                },
                onPlaySfx: null,
                child: GestureDetector(
                  onLongPress: () => _saveLoadout(slot),
                  child: Text(
                    saved != null
                        ? l10n.kitLabel(slot + 1)
                        : l10n.kitSave(slot + 1),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: t.space2),
        GlassCard(
          onTap: _cycleTheme,
          child: Row(
            children: [
              Icon(Icons.palette_rounded, color: t.azure),
              SizedBox(width: t.space2),
              Expanded(
                child: Text(
                  l10n.lockerThemeCycle(l10n.themeLabel(_progress.selectedTheme)),
                  style: t.label,
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: t.inkSoft),
            ],
          ),
        ),
        SizedBox(height: t.space2),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SpacedGridDelegate(),
            itemCount: offers.length,
            itemBuilder: (context, i) {
              final o = offers[i];
              return ShopItemCard(
                offer: o,
                title: offerTitle(context, o),
                owned: true,
                equipped: CosmeticCatalog.isEquipped(_progress, o),
                showNew: false,
                onTap: () => setState(() => _selected = o),
              );
            },
          ),
        ),
        if (_progress.earnedAchievements.isNotEmpty) ...[
          SizedBox(height: t.space2),
          Text(l10n.lockerStickers, style: t.label),
          Wrap(
            spacing: 6,
            children: [
              for (final a in _progress.earnedAchievements)
                SplashBadge(
                  label: l10n.achievementTitle(a),
                  kind: SplashBadgeKind.rare,
                ),
            ],
          ),
        ],
      ],
    );

    final preview = Column(
      children: [
        Expanded(
          child: CosmeticPreview(
            progress: _progress,
            offer: _selected,
            reducedMotion: _progress.reducedMotion,
          ),
        ),
        SizedBox(height: t.space2),
        if (_selected?.stream == StreamStyle.custom ||
            _progress.equippedStream == StreamStyle.custom)
          TextButton(
            onPressed: () async {
              final picked = await showColorPickerDialog(
                context,
                Color(_progress.customStreamColorValue),
                pickersEnabled: const <ColorPickerType, bool>{
                  ColorPickerType.wheel: true,
                  ColorPickerType.primary: true,
                },
                title: Text(l10n.pickCustomStreamColor),
              );
              _commit(_progress.copyWith(
                equippedStream: StreamStyle.custom,
                customStreamColorValue: picked.toARGB32(),
              ));
            },
            child: Text(l10n.customizeDyeColor),
          ),
        SplashButton(
          expanded: true,
          onPressed: _selected == null
              ? null
              : () {
                  final next = CosmeticCatalog.equip(_progress, _selected!);
                  _commit(next);
                },
          child: Text(l10n.shopEquip),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(t.space3),
          child: Column(
            children: [
              Row(
                children: [
                  SplashIconButton(
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  SizedBox(width: t.space2),
                  Text(l10n.lockerTitle, style: t.h2.copyWith(color: t.ink)),
                  const Spacer(),
                  CurrencyPill(coins: _progress.coins),
                ],
              ),
              SizedBox(height: t.space3),
              Expanded(
                child: wide
                    ? Row(
                        children: [
                          Expanded(flex: 3, child: grid),
                          SizedBox(width: t.space3),
                          Expanded(flex: 2, child: preview),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(flex: 3, child: grid),
                          SizedBox(height: t.space2),
                          Expanded(flex: 2, child: preview),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
