import 'dart:math' as math;

import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:scratcher/scratcher.dart';

import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'tactile_ui.dart';

enum ScratchPrizeKind {
  coins20,
  coins35,
  jackpotCoins50,
  extraTimePack,
  steadyHandPack,
  reserveTankPack;

  String get title => switch (this) {
        ScratchPrizeKind.coins20 => '+20 Coins',
        ScratchPrizeKind.coins35 => '+35 Coins',
        ScratchPrizeKind.jackpotCoins50 => '+50 Coins Jackpot!',
        ScratchPrizeKind.extraTimePack => '+1 Extra Time & +10 Coins',
        ScratchPrizeKind.steadyHandPack => '+1 Steady Hand & +10 Coins',
        ScratchPrizeKind.reserveTankPack => '+1 Reserve Tank & +10 Coins',
      };

  int get bonusCoins => switch (this) {
        ScratchPrizeKind.coins20 => 20,
        ScratchPrizeKind.coins35 => 35,
        ScratchPrizeKind.jackpotCoins50 => 50,
        _ => 10,
      };

  SupplyKind? get bonusSupply => switch (this) {
        ScratchPrizeKind.extraTimePack => SupplyKind.extraTime,
        ScratchPrizeKind.steadyHandPack => SupplyKind.steadyHand,
        ScratchPrizeKind.reserveTankPack => SupplyKind.reserveTank,
        _ => null,
      };
}

/// Minimalist tabbed Supply Bag, Wardrobe, Themes, Stickers & Bonus Scratch modal.
class SupplyShopDialog extends StatefulWidget {
  const SupplyShopDialog({
    super.key,
    required this.progress,
    required this.onPurchase,
    this.onProgressUpdated,
    this.onWatchRewardedCoins,
    this.onClaimScratchPrize,
    this.onUnlockAdScratch,
  });

  final PlayerProgress progress;
  final ValueChanged<SupplyKind> onPurchase;
  final ValueChanged<PlayerProgress>? onProgressUpdated;
  final Future<void> Function()? onWatchRewardedCoins;
  final ValueChanged<ScratchPrizeKind>? onClaimScratchPrize;
  final Future<bool> Function()? onUnlockAdScratch;

  @override
  State<SupplyShopDialog> createState() => _SupplyShopDialogState();
}

class _SupplyShopDialogState extends State<SupplyShopDialog> {
  int _tabIndex = 0; // 0: Supplies, 1: Wardrobe, 2: Themes, 3: Stickers, 4: Scratch
  final GlobalKey<ScratcherState> _scratcherKey = GlobalKey<ScratcherState>();
  bool _scratchClaimedThisCard = false;
  int _adTicketCredits = 0;
  late ScratchPrizeKind _currentPrize;
  final math.Random _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _currentPrize = _rollPrize();
  }

  ScratchPrizeKind _rollPrize() {
    final roll = _rng.nextInt(100);
    if (roll < 30) return ScratchPrizeKind.coins20;
    if (roll < 52) return ScratchPrizeKind.coins35;
    if (roll < 64) return ScratchPrizeKind.jackpotCoins50;
    if (roll < 76) return ScratchPrizeKind.extraTimePack;
    if (roll < 88) return ScratchPrizeKind.steadyHandPack;
    return ScratchPrizeKind.reserveTankPack;
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  IconData _iconFor(SupplyKind kind) {
    return switch (kind) {
      SupplyKind.extraTime => Icons.timer_rounded,
      SupplyKind.extraChance => Icons.favorite_rounded,
      SupplyKind.steadyHand => Icons.gps_fixed_rounded,
      SupplyKind.reserveTank => Icons.water_drop_rounded,
    };
  }

  Color _colorFor(SupplyKind kind) {
    return switch (kind) {
      SupplyKind.extraTime => AppColors.mint,
      SupplyKind.extraChance => AppColors.coral,
      SupplyKind.steadyHand => AppColors.gold,
      SupplyKind.reserveTank => AppColors.azure,
    };
  }

  void _update(PlayerProgress next) {
    widget.onProgressUpdated?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.progress;
    final hasFreeScratch = p.dailyScratchDate != _todayKey();
    const tabs = ['Supplies', 'Wardrobe', 'Themes', 'Stickers', 'Scratch'];

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 440),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Supply Bag',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.monetization_on_rounded,
                            size: 15, color: AppColors.goldLip),
                        const SizedBox(width: 4),
                        Text(
                          '${p.coins} Coins',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.ink),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(tabs.length, (i) {
                  final active = _tabIndex == i;
                  final showDot = i == 4 && hasFreeScratch;
                  return InkWell(
                    onTap: () => setState(() => _tabIndex = i),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: active ? AppColors.azure : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tabs[i],
                            style: TextStyle(
                              fontSize: 11.2,
                              fontWeight: FontWeight.w800,
                              color: active
                                  ? Colors.white
                                  : AppColors.inkSecondary,
                            ),
                          ),
                          if (showDot) ...[
                            const SizedBox(width: 5),
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: active ? Colors.white : AppColors.gold,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: switch (_tabIndex) {
                    0 => _buildSuppliesTab(p),
                    1 => _buildWardrobeTab(p),
                    2 => _buildThemesTab(p),
                    3 => _buildStickersTab(p),
                    _ => _buildScratchTab(p, hasFreeScratch),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuppliesTab(PlayerProgress p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.onWatchRewardedCoins != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => widget.onWatchRewardedCoins?.call(),
                icon: const Icon(Icons.ondemand_video_rounded, size: 15),
                label: const Text(
                  '+25 Coins',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
              ),
            ),
          ),
        ...SupplyKind.values.map((kind) {
          final stock = p.stockOf(kind);
          final canAfford = p.coins >= kind.cost;
          final full = stock >= kind.maxStock;
          final color = _colorFor(kind);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_iconFor(kind), color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              kind.title,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Stock: $stock/${kind.maxStock}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          kind.description,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TactileButton(
                    onPressed: (!canAfford || full)
                        ? null
                        : () => widget.onPurchase(kind),
                    backgroundColor:
                        full ? AppColors.surfaceAlt : AppColors.azure,
                    lipColor:
                        full ? AppColors.borderLip : AppColors.azureLip,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    lipHeight: 3,
                    child: Text(
                      full ? 'Full' : '${kind.cost}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildWardrobeTab(PlayerProgress p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('QUICK LOADOUT KITS (SAVE & SWAP)'),
        Row(
          children: List.generate(3, (slot) {
            final saved = slot < p.loadouts.length ? p.loadouts[slot] : null;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: slot < 2 ? 6 : 0),
                child: InkWell(
                  onTap: () {
                    if (saved != null) {
                      _update(p.copyWith(
                        equippedHat: p.unlockedHats.contains(saved.hat)
                            ? saved.hat
                            : p.equippedHat,
                        equippedStream: p.unlockedStreams.contains(saved.stream)
                            ? saved.stream
                            : p.equippedStream,
                        equippedPet: p.unlockedPets.contains(saved.pet)
                            ? saved.pet
                            : p.equippedPet,
                        selectedTheme: saved.theme.isStarterFree ||
                                p.unlockedThemes.contains(saved.theme)
                            ? saved.theme
                            : p.selectedTheme,
                      ));
                    } else {
                      final nextList = [...p.loadouts];
                      nextList.add(
                        LoadoutPreset(
                          name: 'Kit ${slot + 1}',
                          hat: p.equippedHat,
                          stream: p.equippedStream,
                          pet: p.equippedPet,
                          theme: p.selectedTheme,
                        ),
                      );
                      _update(p.copyWith(loadouts: nextList));
                    }
                  },
                  onLongPress: () {
                    final nextList = [...p.loadouts];
                    final kit = LoadoutPreset(
                      name: 'Kit ${slot + 1}',
                      hat: p.equippedHat,
                      stream: p.equippedStream,
                      pet: p.equippedPet,
                      theme: p.selectedTheme,
                    );
                    if (slot < nextList.length) {
                      nextList[slot] = kit;
                    } else {
                      nextList.add(kit);
                    }
                    _update(p.copyWith(loadouts: nextList));
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 7),
                    decoration: BoxDecoration(
                      color: saved != null
                          ? AppColors.surface
                          : AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Center(
                      child: Text(
                        saved != null ? 'Kit ${slot + 1}' : '+ Save ${slot + 1}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        _sectionTitle('HATS'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: CharacterHat.values.map((hat) {
            final owned = p.unlockedHats.contains(hat);
            final equipped = p.equippedHat == hat;
            return _CosmeticChip(
              title: hat.title,
              cost: hat.cost,
              owned: owned,
              equipped: equipped,
              canAfford: p.coins >= hat.cost,
              onTap: () {
                if (owned) {
                  _update(p.copyWith(equippedHat: hat));
                } else if (p.coins >= hat.cost) {
                  _update(p.copyWith(
                    coins: p.coins - hat.cost,
                    unlockedHats: {...p.unlockedHats, hat},
                    equippedHat: hat,
                  ));
                }
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        _sectionTitle('STREAM STYLES'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: StreamStyle.values.map((st) {
            final owned = p.unlockedStreams.contains(st);
            final equipped = p.equippedStream == st;
            return _CosmeticChip(
              title: st.title,
              cost: st.cost,
              owned: owned,
              equipped: equipped,
              canAfford: p.coins >= st.cost,
              onTap: () async {
                if (owned) {
                  _update(p.copyWith(equippedStream: st));
                } else if (p.coins >= st.cost) {
                  _update(p.copyWith(
                    coins: p.coins - st.cost,
                    unlockedStreams: {...p.unlockedStreams, st},
                    equippedStream: st,
                  ));
                }
              },
            );
          }).toList(),
        ),
        if (p.unlockedStreams.contains(StreamStyle.custom) ||
            p.equippedStream == StreamStyle.custom) ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: () async {
              final picked = await showColorPickerDialog(
                context,
                Color(p.customStreamColorValue),
                pickersEnabled: const <ColorPickerType, bool>{
                  ColorPickerType.wheel: true,
                  ColorPickerType.primary: true,
                  ColorPickerType.accent: true,
                },
                enableShadesSelection: true,
                showMaterialName: false,
                showColorName: false,
                title: const Text(
                  'Pick Custom Stream Color',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                ),
                constraints: const BoxConstraints(
                  minHeight: 340,
                  minWidth: 300,
                  maxWidth: 340,
                ),
              );
              _update(
                p.copyWith(
                  equippedStream: StreamStyle.custom,
                  customStreamColorValue: picked.toARGB32(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Color(p.customStreamColorValue),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.ink, width: 1.2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Customize Dye Color',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        _sectionTitle('SIDEKICK PETS'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: CompanionPet.values.map((pet) {
            final owned = p.unlockedPets.contains(pet);
            final equipped = p.equippedPet == pet;
            return _CosmeticChip(
              title: pet.title,
              cost: pet.cost,
              owned: owned,
              equipped: equipped,
              canAfford: p.coins >= pet.cost,
              onTap: () {
                if (owned) {
                  _update(p.copyWith(equippedPet: pet));
                } else if (p.coins >= pet.cost) {
                  _update(p.copyWith(
                    coins: p.coins - pet.cost,
                    unlockedPets: {...p.unlockedPets, pet},
                    equippedPet: pet,
                  ));
                }
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildThemesTab(PlayerProgress p) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: BathroomTheme.values.map((t) {
        final owned = t.isStarterFree || p.unlockedThemes.contains(t);
        final active = p.selectedTheme == t;
        return _CosmeticChip(
          title: t.label,
          cost: t.cost,
          owned: owned,
          equipped: active,
          canAfford: p.coins >= t.cost,
          onTap: () {
            if (owned) {
              _update(p.copyWith(selectedTheme: t));
            } else if (p.coins >= t.cost) {
              _update(p.copyWith(
                coins: p.coins - t.cost,
                unlockedThemes: {...p.unlockedThemes, t},
                selectedTheme: t,
              ));
            }
          },
        );
      }).toList(),
    );
  }

  Widget _buildStickersTab(PlayerProgress p) {
    return Column(
      children: AchievementId.values.map((a) {
        final unlocked = p.earnedAchievements.contains(a);
        return Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: unlocked
                  ? AppColors.mint.withValues(alpha: 0.08)
                  : AppColors.canvas,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: unlocked ? AppColors.mint : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
                  color: unlocked ? AppColors.mint : AppColors.inkMuted,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.title,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: unlocked ? AppColors.ink : AppColors.inkSecondary,
                        ),
                      ),
                      Text(
                        a.description,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  unlocked ? 'Earned' : '+${a.rewardCoins}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: unlocked ? AppColors.mintLip : AppColors.goldLip,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildScratchTab(PlayerProgress p, bool hasFreeDaily) {
    final canScratch = hasFreeDaily || _adTicketCredits > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasFreeDaily
                        ? 'FREE DAILY BONUS TICKET'
                        : _adTicketCredits > 0
                            ? 'BONUS SCRATCH TICKET READY'
                            : 'DAILY TICKET CLAIMED',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.7,
                      color: AppColors.azure,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    canScratch
                        ? 'Rub the metallic foil to reveal your reward.'
                        : 'Unlock another ticket or check back tomorrow.',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.inkSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (canScratch && !_scratchClaimedThisCard) ...[
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  _scratcherKey.currentState?.reveal(
                    duration: const Duration(milliseconds: 200),
                  );
                },
                icon: const Icon(Icons.auto_awesome_rounded, size: 15),
                label: const Text(
                  'Quick Scratch',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                ),
              ),
            ] else if (!canScratch && widget.onUnlockAdScratch != null) ...[
              const SizedBox(width: 8),
              TactileButton(
                onPressed: () async {
                  final ok = await widget.onUnlockAdScratch!.call();
                  if (!ok || !mounted) return;
                  setState(() {
                    _currentPrize = _rollPrize();
                    _scratchClaimedThisCard = false;
                    _adTicketCredits++;
                  });
                  _scratcherKey.currentState?.reset();
                },
                backgroundColor: AppColors.goldLip,
                lipColor: AppColors.gold,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.ondemand_video_rounded, size: 15),
                    SizedBox(width: 5),
                    Text(
                      'New Ticket',
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.goldLip, width: 1.5),
            ),
            child: Scratcher(
              key: _scratcherKey,
              enabled: canScratch && !_scratchClaimedThisCard,
              brushSize: 34,
              threshold: 42,
              accuracy: ScratchAccuracy.medium,
              color: const Color(0xFF94A3B8),
              onThreshold: () {
                if (_scratchClaimedThisCard || !canScratch) return;
                setState(() {
                  _scratchClaimedThisCard = true;
                  if (!hasFreeDaily && _adTicketCredits > 0) {
                    _adTicketCredits--;
                  }
                });
                _scratcherKey.currentState?.reveal(
                  duration: const Duration(milliseconds: 220),
                );
                widget.onClaimScratchPrize?.call(_currentPrize);
              },
              child: Container(
                height: 112,
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.gold.withValues(alpha: 0.16),
                      AppColors.azure.withValues(alpha: 0.10),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _currentPrize.bonusSupply != null
                          ? Icons.inventory_2_rounded
                          : Icons.monetization_on_rounded,
                      size: 32,
                      color: AppColors.goldLip,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      canScratch || _scratchClaimedThisCard
                          ? _currentPrize.title
                          : 'Next ticket awaits!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.9,
          color: AppColors.inkMuted,
        ),
      ),
    );
  }
}

class _CosmeticChip extends StatelessWidget {
  const _CosmeticChip({
    required this.title,
    required this.cost,
    required this.owned,
    required this.equipped,
    required this.canAfford,
    required this.onTap,
  });

  final String title;
  final int cost;
  final bool owned;
  final bool equipped;
  final bool canAfford;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = equipped
        ? AppColors.azure
        : (owned ? AppColors.surface : AppColors.surfaceAlt);
    return InkWell(
      onTap: (!owned && !canAfford) ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: equipped ? AppColors.azureLip : AppColors.border,
          ),
        ),
        child: Text(
          owned
              ? (equipped ? '✓ $title' : title)
              : '$title • $cost',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: equipped
                ? Colors.white
                : ((!owned && !canAfford) ? AppColors.inkMuted : AppColors.ink),
          ),
        ),
      ),
    );
  }
}
