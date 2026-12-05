import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'tactile_ui.dart';

/// Minimalist tabbed Supply Bag, Wardrobe, Themes & Sticker Album modal.
class SupplyShopDialog extends StatefulWidget {
  const SupplyShopDialog({
    super.key,
    required this.progress,
    required this.onPurchase,
    this.onProgressUpdated,
    this.onWatchRewardedCoins,
  });

  final PlayerProgress progress;
  final ValueChanged<SupplyKind> onPurchase;
  final ValueChanged<PlayerProgress>? onProgressUpdated;
  final Future<void> Function()? onWatchRewardedCoins;

  @override
  State<SupplyShopDialog> createState() => _SupplyShopDialogState();
}

class _SupplyShopDialogState extends State<SupplyShopDialog> {
  int _tabIndex = 0; // 0: Supplies, 1: Wardrobe, 2: Themes, 3: Stickers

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
    const tabs = ['Supplies', 'Wardrobe', 'Themes', 'Stickers'];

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
              Row(
                children: List.generate(tabs.length, (i) {
                  final active = _tabIndex == i;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _tabIndex = i),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: active ? AppColors.azure : AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          tabs[i],
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: active ? Colors.white : AppColors.inkSecondary,
                          ),
                        ),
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
                    _ => _buildStickersTab(p),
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
        Row(
          children: [
            const Expanded(
              child: Text(
                'Earn coins naturally by playing. Every level is balanced cleanly without boosts.',
                style: TextStyle(fontSize: 11.5, color: AppColors.inkSecondary),
              ),
            ),
            if (widget.onWatchRewardedCoins != null) ...[
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => widget.onWatchRewardedCoins?.call(),
                icon: const Icon(Icons.ondemand_video_rounded, size: 15),
                label: const Text('+25🪙', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800)),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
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
                      full ? 'Full' : '${kind.cost} 🪙',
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
              onTap: () {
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
                  unlocked ? 'Earned' : '+${a.rewardCoins} 🪙',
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
              : '$title • $cost🪙',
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
