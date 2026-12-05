import 'dart:math' as math;
import 'dart:ui';

import '../models/game_models.dart';

/// 16 handcrafted levels across 4 themed chapters + procedural Endless generator.
class LevelCatalog {
  LevelCatalog._();

  static const int maxStars = 48; // 16 levels * 3 stars

  static String chapterNameForLevel(int index) {
    if (index <= 4) return 'Sunny Loft';
    if (index <= 8) return 'Zen Spa';
    if (index <= 12) return 'Pastel Arcade';
    return 'Moonlight Finale';
  }

  static const List<LevelConfig> campaign = [
    // Chapter 1: Sunny Loft (Levels 1-4)
    LevelConfig(
      index: 1,
      title: 'Morning Warmup',
      subtitle: 'Sunny room, steady pipes. Aim for the cyan bullseye ring!',
      physics: PhysicsParams(density: 1.0, thrust: 1.0, spread: 0.08),
      toiletX: 700.0,
      patienceDrainPerSec: 4.2,
      hint: 'Drag to aim, hold FLOW, hit the gold center for 1.5x fill!',
    ),
    LevelConfig(
      index: 2,
      title: 'Heavy Coffee',
      subtitle: 'Extra Density pulls the stream down faster—arc higher!',
      physics: PhysicsParams(density: 1.65, thrust: 1.06, spread: 0.10),
      toiletX: 720.0,
      patienceDrainPerSec: 4.8,
      hint: 'High Density drops steep. Raise your angle or boost power.',
    ),
    LevelConfig(
      index: 3,
      title: 'Firehose Pressure',
      subtitle: 'Surging Thrust rockets across the loft—ease back on force!',
      physics: PhysicsParams(density: 0.95, thrust: 1.55, spread: 0.14),
      toiletX: 750.0,
      patienceDrainPerSec: 5.0,
      hint: 'Shorten the power arrow so you do not overshoot the tile wall!',
    ),
    LevelConfig(
      index: 4,
      title: 'Sprinkler Head',
      subtitle: 'Wide Spread scatters droplets—center your cone over the bowl.',
      physics: PhysicsParams(density: 1.05, thrust: 1.05, spread: 0.60),
      toiletX: 690.0,
      bowlHalfWidth: 50.0,
      patienceDrainPerSec: 5.2,
      hint: 'Land the middle of the spray right over the bowl center.',
    ),

    // Chapter 2: Zen Spa (Levels 5-8)
    LevelConfig(
      index: 5,
      title: 'Lid Etiquette',
      subtitle: 'Someone left the lid closed. Tap the toilet before flowing!',
      physics: PhysicsParams(density: 1.15, thrust: 1.15, spread: 0.14),
      toiletX: 730.0,
      startsWithLidClosed: true,
      patienceDrainPerSec: 5.3,
      hint: 'Tap the toilet (or LIFT LID) first!',
    ),
    LevelConfig(
      index: 6,
      title: 'Spa Fan Draft',
      subtitle: 'The exhaust fan pushes your stream backward mid-air.',
      physics: PhysicsParams(
        density: 1.0,
        thrust: 1.14,
        spread: 0.14,
        draft: -0.66,
      ),
      toiletX: 725.0,
      patienceDrainPerSec: 5.5,
      hint: 'Strong headwind! Add extra thrust to punch forward.',
    ),
    LevelConfig(
      index: 7,
      title: 'Floating Mist',
      subtitle: 'Low Density floats far across the spa with a gentle tailwind.',
      physics: PhysicsParams(
        density: 0.56,
        thrust: 0.92,
        spread: 0.16,
        draft: 0.28,
      ),
      toiletX: 825.0,
      bowlHalfWidth: 46.0,
      patienceDrainPerSec: 5.6,
      hint: 'Floaty arc! Use a lower, calmer angle.',
    ),
    LevelConfig(
      index: 8,
      title: 'Rolling Throne',
      subtitle: 'The spa toilet glides on smooth floor tracks—lead your shot!',
      physics: PhysicsParams(density: 1.08, thrust: 1.12, spread: 0.15),
      toiletX: 740.0,
      toiletSlideAmplitude: 65.0,
      toiletSlideSpeed: 1.25,
      patienceDrainPerSec: 5.8,
      hint: 'Track the rolling bowl left and right as you stream!',
    ),

    // Chapter 3: Pastel Arcade (Levels 9-12)
    LevelConfig(
      index: 9,
      title: 'Mirror Trick Shot',
      subtitle: 'A divider blocks low shots—lob high or bank off the mirror!',
      physics: PhysicsParams(density: 0.92, thrust: 1.24, spread: 0.12),
      toiletX: 790.0,
      bowlRimY: 388.0,
      patienceDrainPerSec: 5.8,
      deflectors: [
        BounceSurface(
          start: Offset(470, 295),
          end: Offset(470, 470),
          restitution: 0.45,
          label: 'Divider',
        ),
        BounceSurface(
          start: Offset(580, 125),
          end: Offset(745, 195),
          restitution: 0.85,
          label: 'Mirror',
        ),
      ],
      hint: 'Lob cleanly over the divider OR bounce off the Bank Mirror!',
    ),
    LevelConfig(
      index: 10,
      title: 'Swinging Curtain',
      subtitle: 'A bobbing shower curtain blocks the center lane—time the gap!',
      physics: PhysicsParams(density: 1.05, thrust: 1.18, spread: 0.14),
      toiletX: 760.0,
      patienceDrainPerSec: 6.0,
      deflectors: [
        BounceSurface(
          start: Offset(485, 110),
          end: Offset(485, 255),
          restitution: 0.35,
          label: 'Curtain',
          oscillateY: 85.0,
          oscillateSpeed: 1.7,
        ),
      ],
      hint: 'Aim high when the curtain drops or shoot under when it rises!',
    ),
    LevelConfig(
      index: 11,
      title: 'Espresso Mini-Bowl',
      subtitle: 'A narrow designer rim with tailwind and closed lid.',
      physics: PhysicsParams(
        density: 1.28,
        thrust: 1.38,
        spread: 0.22,
        draft: 0.50,
      ),
      toiletX: 775.0,
      bowlHalfWidth: 34.0,
      startsWithLidClosed: true,
      patienceDrainPerSec: 6.2,
      hint: 'Lift the lid and dial in steady precision for the narrow rim!',
    ),
    LevelConfig(
      index: 12,
      title: 'Bumper Pinball',
      subtitle: 'Two angled arcade bumpers reward clever bank angles!',
      physics: PhysicsParams(density: 0.96, thrust: 1.28, spread: 0.12),
      toiletX: 795.0,
      patienceDrainPerSec: 6.2,
      deflectors: [
        BounceSurface(
          start: Offset(460, 325),
          end: Offset(460, 470),
          restitution: 0.4,
          label: 'Divider',
        ),
        BounceSurface(
          start: Offset(540, 115),
          end: Offset(695, 180),
          restitution: 0.85,
          label: 'Mirror',
        ),
        BounceSurface(
          start: Offset(350, 185),
          end: Offset(425, 145),
          restitution: 0.88,
          label: 'Bumper',
        ),
      ],
      hint: 'Use the overhead Mirror or lob above the arcade divider!',
    ),

    // Chapter 4: Moonlight Finale (Levels 13-16)
    LevelConfig(
      index: 13,
      title: 'Sleepy Sway',
      subtitle: 'Groggy posture sways rhythmically while aiming at a sliding bowl.',
      physics: PhysicsParams(
        density: 1.15,
        thrust: 1.10,
        spread: 0.18,
        grogginess: 0.68,
      ),
      toiletX: 735.0,
      toiletSlideAmplitude: 42.0,
      toiletSlideSpeed: 1.1,
      patienceDrainPerSec: 6.2,
      hint: 'Counter-steer smoothly as both you and the bowl sway!',
    ),
    LevelConfig(
      index: 14,
      title: 'Pipe Surge',
      subtitle: 'Plumbing pressure shifts every 3.5 seconds—adapt on the fly!',
      physics: PhysicsParams(
        density: 1.1,
        thrust: 1.05,
        spread: 0.22,
        draft: -0.35,
      ),
      toiletX: 750.0,
      bowlHalfWidth: 44.0,
      surgeIntervalSec: 3.5,
      patienceDrainPerSec: 6.3,
      hint: 'Watch the top-left readout whenever SURGE flashes!',
    ),
    LevelConfig(
      index: 15,
      title: 'Double Trouble',
      subtitle: 'Closed lid, swinging curtain, rolling bowl, and gusty crosswind.',
      physics: PhysicsParams(
        density: 1.18,
        thrust: 1.24,
        spread: 0.20,
        draft: -0.42,
      ),
      toiletX: 760.0,
      startsWithLidClosed: true,
      toiletSlideAmplitude: 48.0,
      toiletSlideSpeed: 1.35,
      patienceDrainPerSec: 6.5,
      deflectors: [
        BounceSurface(
          start: Offset(480, 120),
          end: Offset(480, 240),
          restitution: 0.35,
          label: 'Curtain',
          oscillateY: 75.0,
          oscillateSpeed: 1.5,
        ),
      ],
      hint: 'Lift the lid first, clear the curtain, and lead the moving bowl!',
    ),
    LevelConfig(
      index: 16,
      title: 'Grand Flush Finale',
      subtitle: 'Every modifier active: closed lid, moving pedestal, sway & surges!',
      physics: PhysicsParams(
        density: 1.28,
        thrust: 1.32,
        spread: 0.30,
        draft: -0.52,
        grogginess: 0.50,
      ),
      toiletX: 770.0,
      bowlRimY: 365.0,
      bowlHalfWidth: 41.0,
      startsWithLidClosed: true,
      toiletBobAmplitude: 20.0,
      toiletBobSpeed: 1.7,
      toiletSlideAmplitude: 38.0,
      toiletSlideSpeed: 1.15,
      surgeIntervalSec: 4.0,
      patienceDrainPerSec: 6.6,
      hint: 'Master every element to claim the Grand Flush Trophy!',
    ),
  ];

  static LevelConfig forCampaignIndex(int index) {
    final clamped = index.clamp(1, campaign.length);
    return campaign[clamped - 1];
  }

  static LevelConfig endlessLevel(int streakIndex, {int? seed}) {
    final rng = math.Random((seed ?? 9173) + streakIndex * 7919);
    final difficulty = (streakIndex - 1).clamp(0, 20) / 20.0;

    final density = 0.65 + rng.nextDouble() * (0.85 + 0.45 * difficulty);
    final thrust = 0.8 + rng.nextDouble() * (0.6 + 0.35 * difficulty);
    final spread = 0.1 + rng.nextDouble() * (0.25 + 0.32 * difficulty);
    final draft = (rng.nextDouble() * 2.0 - 1.0) * (0.35 + 0.5 * difficulty);
    final groggy = streakIndex >= 3
        ? rng.nextDouble() * (0.25 + 0.45 * difficulty)
        : 0.0;
    final toiletX = 645.0 + rng.nextDouble() * 185.0;
    final halfWidth = (48.0 - 11.0 * difficulty + (rng.nextDouble() - 0.5) * 6)
        .clamp(33.0, 52.0);
    final closedLid = streakIndex >= 2 && rng.nextDouble() < 0.45;
    final bobAmp = streakIndex >= 5 && rng.nextDouble() < 0.35
        ? 12.0 + rng.nextDouble() * 14.0
        : 0.0;
    final slideAmp = streakIndex >= 4 && rng.nextDouble() < 0.4
        ? 25.0 + rng.nextDouble() * 35.0
        : 0.0;
    final surge = streakIndex >= 6 && rng.nextDouble() < 0.35 ? 4.0 : 0.0;

    return LevelConfig(
      index: streakIndex,
      title: 'Endless Round #$streakIndex',
      subtitle: _describeProcedural(
        density,
        thrust,
        spread,
        draft,
        closedLid,
        slideAmp > 0,
      ),
      physics: PhysicsParams(
        density: double.parse(density.toStringAsFixed(2)),
        thrust: double.parse(thrust.toStringAsFixed(2)),
        spread: double.parse(spread.toStringAsFixed(2)),
        draft: double.parse(draft.toStringAsFixed(2)),
        grogginess: double.parse(groggy.toStringAsFixed(2)),
      ),
      toiletX: toiletX,
      bowlHalfWidth: halfWidth,
      startsWithLidClosed: closedLid,
      toiletBobAmplitude: bobAmp,
      toiletSlideAmplitude: slideAmp,
      surgeIntervalSec: surge,
      patienceDrainPerSec: 5.2 + 1.6 * difficulty,
    );
  }

  static String _describeProcedural(
    double density,
    double thrust,
    double spread,
    double draft,
    bool closedLid,
    bool sliding,
  ) {
    final tags = <String>[];
    if (closedLid) tags.add('Closed Lid');
    if (sliding) tags.add('Moving Bowl');
    if (density > 1.4) tags.add('Heavy Drop');
    if (density < 0.8) tags.add('Floaty');
    if (thrust > 1.35) tags.add('High Pressure');
    if (spread > 0.45) tags.add('Wide Scatter');
    if (draft.abs() > 0.4) {
      tags.add(draft < 0 ? 'Headwind' : 'Tailwind');
    }
    if (tags.isEmpty) return 'Balanced bright conditions.';
    return '${tags.join(' • ')}.';
  }
}
