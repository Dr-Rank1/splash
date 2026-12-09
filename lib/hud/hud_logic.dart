import '../models/game_models.dart';

/// Combo chip tiers shown on the stage strip (x5 / x10 / x15 / x25).
enum ComboTier {
  none,
  x5,
  x10,
  x15,
  x25;

  /// Display multiplier label, or empty when [none].
  String get label => switch (this) {
        ComboTier.none => '',
        ComboTier.x5 => 'x5',
        ComboTier.x10 => 'x10',
        ComboTier.x15 => 'x15',
        ComboTier.x25 => 'x25',
      };

  /// Visual pop scale for the combo chip.
  double get scale => switch (this) {
        ComboTier.none => 0.0,
        ComboTier.x5 => 1.0,
        ComboTier.x10 => 1.12,
        ComboTier.x15 => 1.22,
        ComboTier.x25 => 1.35,
      };
}

/// Maps a raw combo streak to the highest unlocked chip tier.
ComboTier comboTierFor(int streak) {
  if (streak >= 25) return ComboTier.x25;
  if (streak >= 15) return ComboTier.x15;
  if (streak >= 10) return ComboTier.x10;
  if (streak >= 5) return ComboTier.x5;
  return ComboTier.none;
}

/// Low-tank / low-patience warning threshold (pulse + color shift).
const double hudLowResourceThreshold = 0.20;

/// High-mess warning threshold.
const double hudHighMessThreshold = 0.80;

bool isHudLowResource(double ratio) => ratio < hudLowResourceThreshold;

bool isHudHighMess(double ratio) => ratio > hudHighMessThreshold;

/// Blitz clock urgency pulse in the last N seconds.
const double blitzUrgencySeconds = 10.0;

bool isBlitzUrgent(double remainingSec) =>
    remainingSec <= blitzUrgencySeconds && remainingSec >= 0;

/// Baseline physics used to decide which condition chips to show.
const PhysicsParams hudPhysicsBaseline = PhysicsParams(
  density: 1.0,
  thrust: 1.0,
  spread: 0.08,
);

bool densityDiffersFromBaseline(PhysicsParams p) =>
    (p.density - hudPhysicsBaseline.density).abs() >= 0.05;

bool thrustDiffersFromBaseline(PhysicsParams p) =>
    (p.thrust - hudPhysicsBaseline.thrust).abs() >= 0.05;

bool spreadDiffersFromBaseline(PhysicsParams p) =>
    (p.spread - hudPhysicsBaseline.spread).abs() >= 0.03;

bool windActive(PhysicsParams p) => p.draft.abs() >= 0.08;

bool swayActive(PhysicsParams p) => p.grogginess >= 0.1;

/// Stable tip ids for first-time gadget cards.
abstract final class GadgetTipIds {
  static const portal = 'portal';
  static const mirror = 'mirror';
  static const ice = 'ice';
  static const vent = 'vent';
  static const gravityOrb = 'gravity_orb';
  static const windVane = 'wind_vane';
  static const sponge = 'sponge';
  static const bumper = 'bumper';
  static const blocker = 'blocker';
  static const waterwheel = 'waterwheel';
  static const boss = 'boss';
}

/// Tip ids present on [level] that the player has not dismissed yet.
List<String> unseenGadgetTipsFor(
  LevelConfig level,
  Set<String> seenGadgetTips,
) {
  final present = <String>{};
  if (level.portals.isNotEmpty) present.add(GadgetTipIds.portal);
  if (level.deflectors.any((d) => d.isMirror)) present.add(GadgetTipIds.mirror);
  if (level.iceBlocks.isNotEmpty) present.add(GadgetTipIds.ice);
  if (level.airVents.isNotEmpty || level.hasSteamUpdraft) {
    present.add(GadgetTipIds.vent);
  }
  if (level.gravityOrbs.isNotEmpty) present.add(GadgetTipIds.gravityOrb);
  if (level.windVane != null) present.add(GadgetTipIds.windVane);
  if (level.spongePad != null) present.add(GadgetTipIds.sponge);
  if (level.bumpers.isNotEmpty) present.add(GadgetTipIds.bumper);
  if (level.movingBlocker != null) present.add(GadgetTipIds.blocker);
  if (level.waterwheel != null) present.add(GadgetTipIds.waterwheel);
  if (level.isSensorBoss || level.isCarouselBoss) present.add(GadgetTipIds.boss);

  return present.where((id) => !seenGadgetTips.contains(id)).toList();
}

/// Clamps HUD scale preference into the supported range.
double clampHudScale(double value) => value.clamp(0.8, 1.3);
