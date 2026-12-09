import 'package:flutter/material.dart';

import '../../data/cosmetic_catalog.dart';
import '../../data/levels.dart';
import '../../engine/physics_engine.dart';
import '../../models/game_models.dart';
import '../../painters/character_renderer.dart';
import '../../theme/app_theme.dart';
import '../../ui/ui.dart';

/// Live character preview with a soft turntable bob, wearing the offered item.
class CosmeticPreview extends StatefulWidget {
  const CosmeticPreview({
    super.key,
    required this.progress,
    required this.offer,
    this.reducedMotion = false,
  });

  final PlayerProgress progress;
  final CosmeticOffer? offer;
  final bool reducedMotion;

  @override
  State<CosmeticPreview> createState() => _CosmeticPreviewState();
}

class _CosmeticPreviewState extends State<CosmeticPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob;
  late final PhysicsEngine _engine;

  @override
  void initState() {
    super.initState();
    _engine = PhysicsEngine(
      level: LevelCatalog.forCampaignIndex(1),
      randomSeed: 42,
    );
    _bob = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (!widget.reducedMotion) {
      _bob.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = widget.progress;
    final offer = widget.offer;
    final hat = offer?.hat ?? p.equippedHat;
    final pet = offer?.pet ?? p.equippedPet;
    final theme = offer?.theme ?? p.selectedTheme;
    final palette = RoomThemePalette.resolve(theme, 1);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.wallTop, palette.wallBottom],
        ),
        borderRadius: BorderRadius.circular(t.radiusMd),
        border: Border.all(color: t.glassBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(t.radiusMd),
        child: AnimatedBuilder(
          animation: _bob,
          builder: (context, _) {
            final lift = widget.reducedMotion ? 0.0 : _bob.value * 8.0;
            return CustomPaint(
              painter: _PreviewPainter(
                engine: _engine,
                palette: palette,
                hat: hat,
                pet: pet,
                ambient: _bob.value * 6.28,
                lift: lift,
                reducedMotion: widget.reducedMotion,
                streamStyle: offer?.stream ?? p.equippedStream,
                dye: Color(p.customStreamColorValue),
              ),
              child: const SizedBox.expand(),
            );
          },
        ),
      ),
    );
  }
}

class _PreviewPainter extends CustomPainter {
  _PreviewPainter({
    required this.engine,
    required this.palette,
    required this.hat,
    required this.pet,
    required this.ambient,
    required this.lift,
    required this.reducedMotion,
    required this.streamStyle,
    required this.dye,
  });

  final PhysicsEngine engine;
  final RoomThemePalette palette;
  final CharacterHat hat;
  final CompanionPet pet;
  final double ambient;
  final double lift;
  final bool reducedMotion;
  final StreamStyle streamStyle;
  final Color dye;

  @override
  void paint(Canvas canvas, Size size) {
    // Focus on the character column (world ~x148, feet ~y470).
    // Snap scale to 1/64 steps to avoid shimmering sub-pixel aliasing.
    final raw = (size.width / 320.0).clamp(0.35, 1.2);
    final scale = (raw * 64).round() / 64.0;
    canvas.save();
    canvas.translate(
      (size.width * 0.5 - 148 * scale).roundToDouble(),
      (size.height * 0.92 - 470 * scale).roundToDouble(),
    );
    canvas.scale(scale);
    canvas.translate(0, -lift.roundToDouble());

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(148, 478), width: 160, height: 28),
      Paint()..color = palette.matOuter.withValues(alpha: 0.35),
    );

    CharacterRenderer.paintCharacter(
      canvas,
      engine: engine,
      palette: palette,
      ambientTime: ambient,
      reducedMotion: reducedMotion,
      equippedHat: hat,
      equippedPet: pet,
    );

    if (streamStyle != StreamStyle.classic || dye.toARGB32() != 0xFF38BDF8) {
      final (edge, core) = _streamSwatch(streamStyle, dye);
      canvas.drawCircle(const Offset(240, 300), 14, Paint()..color = edge);
      canvas.drawCircle(const Offset(240, 300), 8, Paint()..color = core);
    }
    canvas.restore();
  }

  (Color, Color) _streamSwatch(StreamStyle style, Color custom) =>
      switch (style) {
        StreamStyle.classic => (AppColors.streamEdge, AppColors.streamCore),
        StreamStyle.sparklingSoda =>
          (const Color(0xFF0EA5E9), const Color(0xFFE0F2FE)),
        StreamStyle.frostSlush =>
          (const Color(0xFF0284C7), const Color(0xFFBAE6FD)),
        StreamStyle.stardust => (AppColors.violet, const Color(0xFFFDE047)),
        StreamStyle.goldenChampagne =>
          (const Color(0xFFD97706), const Color(0xFFFEF08A)),
        StreamStyle.rainbowPrism =>
          (const Color(0xFFEC4899), const Color(0xFFA78BFA)),
        StreamStyle.custom => (
            Color.lerp(custom, Colors.black, 0.24) ?? custom,
            Color.lerp(custom, Colors.white, 0.42) ?? custom,
          ),
        StreamStyle.lavaGlow =>
          (const Color(0xFFEA580C), const Color(0xFFFDE047)),
        StreamStyle.mintTea =>
          (const Color(0xFF0F766E), const Color(0xFFA7F3D0)),
        StreamStyle.neonPulse =>
          (const Color(0xFFD946EF), const Color(0xFFF0ABFC)),
      };

  @override
  bool shouldRepaint(covariant _PreviewPainter old) =>
      old.hat != hat ||
      old.pet != pet ||
      old.lift != lift ||
      old.streamStyle != streamStyle ||
      old.ambient != ambient;
}
