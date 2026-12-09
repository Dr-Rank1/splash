import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mesh/mesh.dart';
import 'package:wave/wave.dart';

import '../../engine/physics_engine.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../painters/bathroom_painter.dart';
import '../../services/shader_service.dart';
import '../../theme/app_theme.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'floating_droplets.dart';

/// Dimmed live bathroom preview + mesh wash + wave horizon + vignette.
class HomeBackground extends StatelessWidget {
  const HomeBackground({
    super.key,
    required this.engine,
    required this.progress,
    required this.ambientTime,
    required this.parallax,
    required this.l10n,
    this.shaderService,
  });

  final PhysicsEngine engine;
  final PlayerProgress progress;
  final double ambientTime;
  final Offset parallax;
  final AppLocalizations l10n;
  final ShaderService? shaderService;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RoomThemePalette.resolve(progress.selectedTheme, 1);
    final reduced = progress.reducedMotion;
    final painterLabels = {
      'tapToLift': l10n.painterTapToLift,
      'bankMirror': l10n.painterBankMirror,
      'sleepZzz': l10n.painterSleepZzz,
      'sleepAlert': l10n.painterSleepAlert,
      'sleepHey': l10n.painterSleepHey,
    };

    return Stack(
      fit: StackFit.expand,
      children: [
        Transform.translate(
          offset: parallax * 10,
          child: Opacity(
            opacity: palette.isNight ? 0.16 : 0.30,
            child: CustomPaint(
              painter: BathroomPainter(
                engine: engine,
                palette: palette,
                ambientTime: ambientTime,
                showTrajectoryHint: false,
                reducedMotion: reduced,
                equippedHat: progress.equippedHat,
                equippedPet: progress.equippedPet,
                streamStyle: progress.equippedStream,
                customStreamColor: Color(progress.customStreamColorValue),
                streamShader: shaderService?.streamShader,
                rippleShader: shaderService?.rippleShader,
                resolveCallout: l10n.callout,
                painterLabels: painterLabels,
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                t.canvas.withValues(alpha: 0.94),
                t.canvas.withValues(alpha: 0.78),
                t.canvas.withValues(alpha: 0.92),
              ],
            ),
          ),
        ),
        IgnorePointer(
          child: Builder(
            builder: (context) {
              final motion = reduced ? 0.0 : 1.0;
              final driftX =
                  math.sin(ambientTime * 0.42) * 0.08 * motion + parallax.dx * 0.02;
              final driftY =
                  math.cos(ambientTime * 0.35) * 0.08 * motion + parallax.dy * 0.02;
              final base = t.canvas.withValues(alpha: 0.22);
              return OMeshGradient(
                mesh: OMeshRect(
                  width: 3,
                  height: 3,
                  smoothColors: true,
                  vertices: [
                    OVertex(0.0, 0.0),
                    OVertex(0.5 + driftX, 0.0),
                    OVertex(1.0, 0.0),
                    OVertex(0.0, 0.5 - driftY),
                    OVertex(0.5 - driftX, 0.5 + driftY),
                    OVertex(1.0, 0.5 + driftY),
                    OVertex(0.0, 1.0),
                    OVertex(0.5 - driftX, 1.0),
                    OVertex(1.0, 1.0),
                  ],
                  colors: [
                    t.azure.withValues(alpha: palette.isNight ? 0.14 : 0.10),
                    base,
                    t.aqua.withValues(alpha: palette.isNight ? 0.12 : 0.08),
                    base,
                    t.violet.withValues(alpha: palette.isNight ? 0.10 : 0.07),
                    base,
                    t.aqua.withValues(alpha: 0.08),
                    base,
                    t.azure.withValues(alpha: 0.10),
                  ],
                ),
              );
            },
          ),
        ),
        FloatingDroplets(time: ambientTime, enabled: !reduced),
        if (!reduced)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 72,
            child: IgnorePointer(
              child: LayoutBuilder(
                builder: (context, constraints) => WaveWidget(
                  config: CustomConfig(
                    colors: [
                      t.azure.withValues(alpha: palette.isNight ? 0.14 : 0.11),
                      t.aqua.withValues(alpha: palette.isNight ? 0.10 : 0.08),
                    ],
                    durations: const [7500, 5200],
                    heightPercentages: const [0.35, 0.55],
                  ),
                  size: Size(constraints.maxWidth, 72),
                  waveAmplitude: 8,
                  waveFrequency: 1.5,
                ),
              ),
            ),
          ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.1),
                radius: 1.15,
                colors: [
                  Colors.transparent,
                  t.ink.withValues(alpha: palette.isNight ? 0.28 : 0.12),
                ],
                stops: const [0.55, 1.0],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
