import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../engine/physics_engine.dart';
import '../feel/character_mood.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Draws the character with dynamic outfits (astronaut, hiker, chef, king, etc.)
/// and dynamic stances (crouched, tiptoe crate, rocking plank, floating zero-G).
class CharacterRenderer {
  const CharacterRenderer._();

  static void paintCharacter(
    Canvas canvas, {
    required PhysicsEngine engine,
    required RoomThemePalette palette,
    required double ambientTime,
    required bool reducedMotion,
    CharacterHat equippedHat = CharacterHat.stageDefault,
    CompanionPet equippedPet = CompanionPet.none,
    CharacterMood mood = CharacterMood.calm,
    bool polish = true,
    double appearanceAlpha = 1.0,
    bool outlineOnly = false,
  }) {
    Color fade(Color c) => appearanceAlpha >= 1.0
        ? c
        : c.withValues(alpha: (c.a * appearanceAlpha).clamp(0.0, 1.0));
    Paint fill(Color c) {
      if (outlineOnly) {
        return Paint()
          ..color = fade(AppColors.azure)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6;
      }
      return Paint()..color = fade(c);
    }
    final foot = engine.characterFootPosition;
    final stance = engine.level.stance;
    final outfit = engine.level.outfit;

    if (equippedPet != CompanionPet.none && !outlineOnly) {
      _paintCompanionPet(
        canvas,
        pet: equippedPet,
        anchor: Offset(foot.dx - 52, WorldMetrics.floorY),
        engine: engine,
        ambientTime: ambientTime,
        reducedMotion: reducedMotion,
        polish: polish,
      );
    }

    // Platform prop beneath character for tiptoe or balancing stances!
    if (!outlineOnly && stance == CharacterStance.tiptoe) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(foot.dx - 32, foot.dy, 64, 38),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFFB45309),
      );
      canvas.drawLine(
        Offset(foot.dx - 28, foot.dy + 19),
        Offset(foot.dx + 28, foot.dy + 19),
        Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 3,
      );
    } else if (!outlineOnly && stance == CharacterStance.balancing) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(foot.dx, foot.dy + 4), width: 76, height: 10),
          const Radius.circular(5),
        ),
        Paint()..color = const Color(0xFF78350F),
      );
    }

    final moodLean = switch (mood) {
      CharacterMood.panic => 4.0,
      CharacterMood.joy || CharacterMood.relief => -2.5,
      CharacterMood.oops => 3.0,
      CharacterMood.focused => 1.2,
      CharacterMood.calm => 0.0,
    };
    final leanDeg = (engine.effectiveAngleDeg - 28.0) * 0.22 + moodLean;
    final leanRad = leanDeg * math.pi / 180.0;
    final urgentHop = (!reducedMotion &&
            (mood == CharacterMood.panic ||
                (engine.patience < 0.34 && !engine.isFlowing)))
        ? math.sin(ambientTime * 16.0).abs() * 5.0
        : 0.0;
    final victoryBounce = (!reducedMotion &&
            (mood == CharacterMood.relief ||
                mood == CharacterMood.joy ||
                engine.isWon))
        ? math.sin(ambientTime * 10.0).abs() *
            (mood == CharacterMood.joy ? 8.0 : 14.0)
        : 0.0;
    final breathe = reducedMotion
        ? 0.0
        : math.sin(ambientTime * (mood == CharacterMood.focused ? 3.2 : 2.4)) *
            (mood == CharacterMood.focused ? 1.2 : 1.8);

    final baseX = foot.dx;
    final footY = foot.dy - urgentHop - victoryBounce;
    final legH = stance == CharacterStance.crouching ? 50.0 : 82.0;

    final colors = _outfitColors(outfit, palette);
    var pantColor = colors.$1;
    var shirtColor = colors.$2;
    var shoeColor = colors.$3;
    if (outlineOnly) {
      pantColor = AppColors.azure;
      shirtColor = AppColors.azure;
      shoeColor = AppColors.azure;
    }

    // Squash / stretch on flow start or hard lean (Medium+ polish).
    final aimLeanAbs = leanDeg.abs();
    final flowSquash = (!reducedMotion && polish && engine.isFlowing) ? 1.0 : 0.0;
    final squashX = 1.0 + flowSquash * 0.06 + (polish ? aimLeanAbs * 0.002 : 0.0);
    final squashY = 1.0 - flowSquash * 0.05 - (polish ? aimLeanAbs * 0.0015 : 0.0);
    if (polish && (squashX - 1.0).abs() > 0.002) {
      canvas.save();
      canvas.translate(baseX, footY);
      canvas.scale(squashX, squashY);
      canvas.translate(-baseX, -footY);
    }

    // Legs (bent forward when crouching!) — smoother rounded limbs.
    if (stance == CharacterStance.crouching) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(baseX - 18, footY - 46, 18, 42),
          const Radius.circular(7),
        ),
        fill(pantColor),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(baseX + 2, footY - 48, 18, 44),
          const Radius.circular(7),
        ),
        fill(pantColor),
      );
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(baseX - 18, footY - legH, 16, legH - 6),
          const Radius.circular(7),
        ),
        fill(pantColor),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(baseX + 2, footY - legH, 16, legH - 6),
          const Radius.circular(7),
        ),
        fill(pantColor),
      );
    }

    // Shoes / Boots
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(baseX - 20, footY - 12, 26, 12),
        const Radius.circular(6),
      ),
      fill(shoeColor),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(baseX + 2, footY - 12, 28, 12),
        const Radius.circular(6),
      ),
      fill(shoeColor),
    );

    canvas.save();
    canvas.translate(baseX, footY - legH + 2);
    canvas.rotate(-leanRad);

    // Royal King Cape behind torso
    if (!outlineOnly && outfit == CharacterOutfit.king) {
      canvas.drawPath(
        Path()
          ..moveTo(-16, -70 + breathe)
          ..lineTo(-36, 12)
          ..lineTo(6, 12)
          ..close(),
        Paint()..color = const Color(0xFF9333EA),
      );
    }
    // Hiker Backpack behind torso
    if (!outlineOnly &&
        (outfit == CharacterOutfit.hiker || outfit == CharacterOutfit.astronaut)) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-34, -68 + breathe, 16, 48),
          const Radius.circular(7),
        ),
        Paint()
          ..color = outfit == CharacterOutfit.astronaut
              ? const Color(0xFFCBD5E1)
              : const Color(0xFF15803D),
      );
    }

    // Torso
    final shirtRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(-22, -74 + breathe, 44, 78),
      const Radius.circular(14),
    );
    canvas.drawRRect(shirtRect, fill(shirtColor));
    if (polish && !outlineOnly) {
      // Soft shirt sheen
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-16, -68 + breathe, 14, 40),
          const Radius.circular(8),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.12),
      );
      _paintOutfitDetails(
        canvas,
        outfit: outfit,
        breathe: breathe,
        shirtColor: shirtColor,
      );
    }

    if (!outlineOnly && outfit == CharacterOutfit.worker) {
      // High-vis vest stripes
      canvas.drawRect(
        Rect.fromLTWH(-18, -42 + breathe, 36, 10),
        Paint()..color = const Color(0xFFFDE047),
      );
    }

    // Arm (raises happily on victory!)
    final armRaise = engine.isWon ? -26.0 : 0.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8, -56 + breathe + armRaise, 24, 13),
        const Radius.circular(6),
      ),
      fill(shirtColor),
    );
    if (!outlineOnly) {
      canvas.drawCircle(
        Offset(33, -49 + breathe + armRaise),
        6.5,
        Paint()
          ..color = outfit == CharacterOutfit.astronaut
              ? Colors.white
              : const Color(0xFFF3C3A1),
      );
    }

    // Head
    final headCenter = Offset(2, -110 + breathe);
    canvas.drawCircle(
      headCenter,
      27,
      fill(const Color(0xFFF5C6A5)),
    );

    if (!outlineOnly && outfit == CharacterOutfit.astronaut) {
      // Space helmet bubble + reflective blue visor
      canvas.drawCircle(
        headCenter,
        32,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: headCenter + const Offset(8, -2),
            width: 28,
            height: 20,
          ),
          const Radius.circular(10),
        ),
        Paint()..color = const Color(0xFF0EA5E9),
      );
    } else if (!outlineOnly) {
      _paintHeadgearAndFace(
        canvas,
        headCenter: headCenter,
        outfit: outfit,
        equippedHat: equippedHat,
        engine: engine,
        ambientTime: ambientTime,
        reducedMotion: reducedMotion,
        mood: mood,
      );
    }

    canvas.restore(); // lean

    if (polish && (squashX - 1.0).abs() > 0.002) {
      canvas.restore(); // squash
    }
  }

  static void _paintOutfitDetails(
    Canvas canvas, {
    required CharacterOutfit outfit,
    required double breathe,
    required Color shirtColor,
  }) {
    switch (outfit) {
      case CharacterOutfit.pajamas:
        canvas.drawCircle(
          Offset(-8, -50 + breathe),
          3.5,
          Paint()..color = Colors.white.withValues(alpha: 0.7),
        );
        canvas.drawCircle(
          Offset(6, -38 + breathe),
          3.0,
          Paint()..color = Colors.white.withValues(alpha: 0.55),
        );
      case CharacterOutfit.hiker:
        canvas.drawRect(
          Rect.fromLTWH(-10, -30 + breathe, 20, 4),
          Paint()..color = const Color(0xFFD97706),
        );
      case CharacterOutfit.camper:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-18, -58 + breathe, 12, 8),
            const Radius.circular(2),
          ),
          Paint()..color = const Color(0xFF166534),
        );
      case CharacterOutfit.hoodie:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -78 + breathe),
            width: 36,
            height: 14,
          ),
          Paint()..color = Color.lerp(shirtColor, Colors.black, 0.18)!,
        );
      case CharacterOutfit.sailor:
        canvas.drawRect(
          Rect.fromLTWH(-18, -70 + breathe, 36, 6),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(0, -52 + breathe),
          4,
          Paint()..color = const Color(0xFFDC2626),
        );
      case CharacterOutfit.worker:
        break; // stripes painted above
      case CharacterOutfit.casual:
        canvas.drawRect(
          Rect.fromLTWH(-6, -48 + breathe, 12, 3),
          Paint()..color = Colors.white.withValues(alpha: 0.5),
        );
      case CharacterOutfit.chef:
        canvas.drawRect(
          Rect.fromLTWH(-20, -40 + breathe, 40, 5),
          Paint()..color = Colors.white,
        );
      case CharacterOutfit.festival:
        for (final dx in [-12.0, 0.0, 12.0]) {
          canvas.drawCircle(
            Offset(dx, -46 + breathe),
            3.2,
            Paint()
              ..color = dx == 0
                  ? const Color(0xFFFACC15)
                  : const Color(0xFFEC4899),
          );
        }
      case CharacterOutfit.astronaut:
        canvas.drawCircle(
          Offset(10, -48 + breathe),
          4,
          Paint()..color = const Color(0xFF22D3EE),
        );
      case CharacterOutfit.king:
        canvas.drawRect(
          Rect.fromLTWH(-14, -36 + breathe, 28, 5),
          Paint()..color = AppColors.gold,
        );
    }
  }

  static (Color pant, Color shirt, Color shoe) _outfitColors(
    CharacterOutfit outfit,
    RoomThemePalette palette,
  ) {
    return switch (outfit) {
      CharacterOutfit.pajamas => (
          palette.pajamaSecondary,
          palette.pajamaPrimary,
          palette.pajamaPrimary,
        ),
      CharacterOutfit.hiker => (
          const Color(0xFF78350F),
          const Color(0xFFEA580C),
          const Color(0xFF451A03),
        ),
      CharacterOutfit.camper => (
          const Color(0xFF1E3A8A),
          const Color(0xFFDC2626),
          const Color(0xFF334155),
        ),
      CharacterOutfit.hoodie => (
          const Color(0xFF334155),
          const Color(0xFF6366F1),
          const Color(0xFF0F172A),
        ),
      CharacterOutfit.sailor => (
          const Color(0xFF1E40AF),
          const Color(0xFFF8FAFC),
          const Color(0xFF1E293B),
        ),
      CharacterOutfit.worker => (
          const Color(0xFF1D4ED8),
          const Color(0xFFF97316),
          const Color(0xFF451A03),
        ),
      CharacterOutfit.casual => (
          const Color(0xFF475569),
          const Color(0xFF10B981),
          const Color(0xFF1E293B),
        ),
      CharacterOutfit.chef => (
          const Color(0xFF0F172A),
          const Color(0xFFFFFFFF),
          const Color(0xFF334155),
        ),
      CharacterOutfit.festival => (
          const Color(0xFFEC4899),
          const Color(0xFFFACC15),
          const Color(0xFF7C3AED),
        ),
      CharacterOutfit.astronaut => (
          const Color(0xFFE2E8F0),
          const Color(0xFFF8FAFC),
          const Color(0xFF64748B),
        ),
      CharacterOutfit.king => (
          const Color(0xFF4C1D95),
          const Color(0xFF7C3AED),
          const Color(0xFFD97706),
        ),
    };
  }

  static void _paintHeadgearAndFace(
    Canvas canvas, {
    required Offset headCenter,
    required CharacterOutfit outfit,
    required CharacterHat equippedHat,
    required PhysicsEngine engine,
    required double ambientTime,
    required bool reducedMotion,
    CharacterMood mood = CharacterMood.calm,
  }) {
    // Hair
    canvas.drawPath(
      Path()
        ..moveTo(headCenter.dx - 26, headCenter.dy - 4)
        ..quadraticBezierTo(
          headCenter.dx - 22,
          headCenter.dy - 36,
          headCenter.dx + 4,
          headCenter.dy - 34,
        )
        ..lineTo(headCenter.dx + 22, headCenter.dy - 22)
        ..quadraticBezierTo(
          headCenter.dx + 14,
          headCenter.dy - 14,
          headCenter.dx - 8,
          headCenter.dy - 16,
        )
        ..close(),
      Paint()..color = const Color(0xFF282038),
    );

    if (equippedHat != CharacterHat.stageDefault) {
      _paintCustomHat(
        canvas,
        headCenter: headCenter,
        hat: equippedHat,
        ambientTime: ambientTime,
        reducedMotion: reducedMotion,
      );
    } else {
      // Distinct Hat/Gear per stage outfit
    switch (outfit) {
      case CharacterOutfit.worker:
        canvas.drawArc(
          Rect.fromCenter(center: headCenter + const Offset(0, -16), width: 58, height: 42),
          math.pi,
          math.pi,
          true,
          Paint()..color = AppColors.gold,
        );
        canvas.drawRect(
          Rect.fromLTWH(headCenter.dx - 30, headCenter.dy - 18, 66, 7),
          Paint()..color = AppColors.goldLip,
        );
      case CharacterOutfit.chef:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(headCenter.dx - 20, headCenter.dy - 50, 40, 32),
            const Radius.circular(12),
          ),
          Paint()..color = Colors.white,
        );
      case CharacterOutfit.king:
        canvas.drawPath(
          Path()
            ..moveTo(headCenter.dx - 20, headCenter.dy - 22)
            ..lineTo(headCenter.dx - 16, headCenter.dy - 44)
            ..lineTo(headCenter.dx - 4, headCenter.dy - 32)
            ..lineTo(headCenter.dx + 2, headCenter.dy - 48)
            ..lineTo(headCenter.dx + 10, headCenter.dy - 32)
            ..lineTo(headCenter.dx + 20, headCenter.dy - 44)
            ..lineTo(headCenter.dx + 22, headCenter.dy - 22)
            ..close(),
          Paint()..color = AppColors.gold,
        );
      case CharacterOutfit.camper:
        canvas.drawArc(
          Rect.fromCenter(center: headCenter + const Offset(0, -14), width: 52, height: 38),
          math.pi,
          math.pi,
          true,
          Paint()..color = AppColors.coral,
        );
      case CharacterOutfit.hiker || CharacterOutfit.festival:
        canvas.drawRect(
          Rect.fromLTWH(headCenter.dx - 34, headCenter.dy - 22, 68, 7),
          Paint()..color = const Color(0xFFB45309),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(headCenter.dx - 20, headCenter.dy - 38, 40, 18),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFFD97706),
        );
      case CharacterOutfit.sailor:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(headCenter.dx - 22, headCenter.dy - 36, 44, 16),
            const Radius.circular(6),
          ),
          Paint()..color = Colors.white,
        );
      default:
        break;
      }
    }

    // Face — mood drives brows / mouth; eyes track the target.
    final eyeCenter = Offset(headCenter.dx + 11, headCenter.dy - 2);
    final effectiveMood = engine.isWon
        ? CharacterMood.relief
        : (engine.failReason != FailReason.none
            ? CharacterMood.oops
            : mood);

    final target = Offset(engine.currentToiletX, engine.currentBowlRimY);
    final look = Offset(
      (target.dx - headCenter.dx).clamp(-18.0, 18.0) / 18.0,
      (target.dy - headCenter.dy).clamp(-24.0, 24.0) / 24.0,
    );
    final pupilOff = Offset(look.dx * 2.2, look.dy * 1.6);

    _paintBrows(canvas, eyeCenter, effectiveMood);

    if (effectiveMood == CharacterMood.relief ||
        effectiveMood == CharacterMood.joy) {
      canvas.drawArc(
        Rect.fromCenter(center: eyeCenter, width: 11, height: 8),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xFF1F1930)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(headCenter.dx + 10, headCenter.dy + 10),
          width: effectiveMood == CharacterMood.joy ? 16 : 14,
          height: effectiveMood == CharacterMood.joy ? 12 : 10,
        ),
        0,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xFF8C3B3B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    } else if (effectiveMood == CharacterMood.oops) {
      canvas.drawCircle(eyeCenter, 5.0, Paint()..color = Colors.white);
      canvas.drawCircle(
        eyeCenter + pupilOff,
        2.2,
        Paint()..color = const Color(0xFF1F1930),
      );
      // Soft "O" mouth — spill oops, not punishing.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(headCenter.dx + 8, headCenter.dy + 10),
          width: 9,
          height: 8,
        ),
        Paint()..color = const Color(0xFF8C3B3B).withValues(alpha: 0.55),
      );
      canvas.drawCircle(
        Offset(headCenter.dx + 6, headCenter.dy + 8),
        5.5,
        Paint()..color = AppColors.coral.withValues(alpha: 0.35),
      );
    } else {
      final blinkCycle = ambientTime % 3.2;
      final isBlinking = !reducedMotion && blinkCycle > 3.06;
      final eyeR = effectiveMood == CharacterMood.panic ? 5.4 : 4.5;
      if (isBlinking) {
        canvas.drawLine(
          eyeCenter - const Offset(4, 0),
          eyeCenter + const Offset(4, 0),
          Paint()
            ..color = const Color(0xFF1F1930)
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
      } else {
        canvas.drawCircle(eyeCenter, eyeR, Paint()..color = Colors.white);
        canvas.drawCircle(
          eyeCenter + pupilOff + const Offset(0.4, 0),
          effectiveMood == CharacterMood.focused ? 2.4 : 2.1,
          Paint()..color = const Color(0xFF1F1930),
        );
      }
      if (outfit == CharacterOutfit.festival) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: eyeCenter + const Offset(2, 0),
              width: 18,
              height: 10,
            ),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFF0F172A),
        );
      }
      if (effectiveMood == CharacterMood.panic || engine.patience < 0.34) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(headCenter.dx - 11, headCenter.dy - 8),
            width: 5,
            height: 8,
          ),
          Paint()..color = AppColors.waterCyan,
        );
      }
      // Small mouth hint for focused / calm.
      if (effectiveMood == CharacterMood.focused) {
        canvas.drawLine(
          Offset(headCenter.dx + 4, headCenter.dy + 11),
          Offset(headCenter.dx + 14, headCenter.dy + 11),
          Paint()
            ..color = const Color(0xFF8C3B3B)
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  static void _paintBrows(Canvas canvas, Offset eyeCenter, CharacterMood mood) {
    final paint = Paint()
      ..color = const Color(0xFF1F1930)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final left = eyeCenter + const Offset(-7, -7);
    final right = eyeCenter + const Offset(6, -7);
    switch (mood) {
      case CharacterMood.panic:
        canvas.drawLine(left + const Offset(-2, 2), left + const Offset(5, -2), paint);
        canvas.drawLine(right + const Offset(-4, -2), right + const Offset(4, 2), paint);
      case CharacterMood.focused:
        canvas.drawLine(left + const Offset(-1, 1), left + const Offset(6, 0), paint);
        canvas.drawLine(right + const Offset(-5, 0), right + const Offset(3, 1), paint);
      case CharacterMood.oops:
        canvas.drawLine(left + const Offset(-2, -1), left + const Offset(5, 2), paint);
        canvas.drawLine(right + const Offset(-4, 2), right + const Offset(4, -1), paint);
      case CharacterMood.joy:
      case CharacterMood.relief:
        canvas.drawArc(
          Rect.fromCenter(center: left + const Offset(2, 1), width: 10, height: 6),
          math.pi * 1.1,
          math.pi * 0.7,
          false,
          paint,
        );
      case CharacterMood.calm:
        break;
    }
  }

  static void _paintCustomHat(
    Canvas canvas, {
    required Offset headCenter,
    required CharacterHat hat,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    switch (hat) {
      case CharacterHat.stageDefault:
        break;
      case CharacterHat.propellerCap:
        canvas.drawArc(
          Rect.fromCenter(center: headCenter + const Offset(0, -14), width: 54, height: 38),
          math.pi,
          math.pi,
          true,
          Paint()..color = AppColors.azure,
        );
        canvas.drawRect(
          Rect.fromLTWH(headCenter.dx - 2, headCenter.dy - 42, 4, 10),
          Paint()..color = AppColors.ink,
        );
        final span = reducedMotion ? 16.0 : math.sin(ambientTime * 18.0) * 18.0;
        canvas.drawLine(
          Offset(headCenter.dx - span, headCenter.dy - 42),
          Offset(headCenter.dx + span, headCenter.dy - 42),
          Paint()
            ..color = AppColors.gold
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round,
        );
      case CharacterHat.duckFloat:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(headCenter.dx - 28, headCenter.dy - 26, 56, 12),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFFFACC15),
        );
        canvas.drawOval(
          Rect.fromCenter(center: headCenter + const Offset(20, -28), width: 12, height: 7),
          Paint()..color = const Color(0xFFF97316),
        );
      case CharacterHat.wizardHat:
        canvas.drawOval(
          Rect.fromCenter(center: headCenter + const Offset(0, -18), width: 66, height: 12),
          Paint()..color = AppColors.violetLip,
        );
        canvas.drawPath(
          Path()
            ..moveTo(headCenter.dx - 20, headCenter.dy - 20)
            ..lineTo(headCenter.dx + 4, headCenter.dy - 64)
            ..lineTo(headCenter.dx + 20, headCenter.dy - 20)
            ..close(),
          Paint()..color = AppColors.violet,
        );
        canvas.drawCircle(
          headCenter + const Offset(4, -40),
          3.5,
          Paint()..color = AppColors.gold,
        );
      case CharacterHat.diverHelmet:
        canvas.drawCircle(
          headCenter,
          31,
          Paint()..color = const Color(0xFFD97706).withValues(alpha: 0.72),
        );
        canvas.drawCircle(
          headCenter + const Offset(10, -2),
          12,
          Paint()..color = const Color(0xFFBAE6FD),
        );
      case CharacterHat.crown:
        canvas.drawPath(
          Path()
            ..moveTo(headCenter.dx - 20, headCenter.dy - 22)
            ..lineTo(headCenter.dx - 16, headCenter.dy - 45)
            ..lineTo(headCenter.dx - 4, headCenter.dy - 33)
            ..lineTo(headCenter.dx + 2, headCenter.dy - 49)
            ..lineTo(headCenter.dx + 10, headCenter.dy - 33)
            ..lineTo(headCenter.dx + 20, headCenter.dy - 45)
            ..lineTo(headCenter.dx + 22, headCenter.dy - 22)
            ..close(),
          Paint()..color = AppColors.gold,
        );
      case CharacterHat.cowboyHat:
        canvas.drawOval(
          Rect.fromCenter(
              center: headCenter + const Offset(0, -22), width: 78, height: 14),
          Paint()..color = const Color(0xFF92400E),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: headCenter + const Offset(0, -32),
                width: 36,
                height: 18),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFFB45309),
        );
        canvas.drawRect(
          Rect.fromLTWH(headCenter.dx - 10, headCenter.dy - 8, 20, 6),
          Paint()..color = const Color(0xFFDC2626),
        );
      case CharacterHat.partyCone:
        final wobble =
            reducedMotion ? 0.0 : math.sin(ambientTime * 6.0) * 4.0;
        canvas.drawPath(
          Path()
            ..moveTo(headCenter.dx - 16 + wobble, headCenter.dy - 18)
            ..lineTo(headCenter.dx + wobble, headCenter.dy - 58)
            ..lineTo(headCenter.dx + 16 + wobble, headCenter.dy - 18)
            ..close(),
          Paint()..color = const Color(0xFFEC4899),
        );
        for (final dx in [-8.0, 0.0, 8.0]) {
          canvas.drawCircle(
            headCenter + Offset(dx + wobble, -30),
            2.5,
            Paint()..color = Colors.white,
          );
        }
      case CharacterHat.snorkelMask:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: headCenter + const Offset(0, -2),
                width: 44,
                height: 28),
            const Radius.circular(12),
          ),
          Paint()..color = const Color(0xFF0EA5E9).withValues(alpha: 0.55),
        );
        canvas.drawCircle(
          headCenter + const Offset(18, -28),
          5,
          Paint()..color = const Color(0xFF64748B),
        );
        canvas.drawPath(
          Path()
            ..moveTo(headCenter.dx + 18, headCenter.dy - 28)
            ..quadraticBezierTo(
              headCenter.dx + 36,
              headCenter.dy - 48,
              headCenter.dx + 28,
              headCenter.dy - 62,
            ),
          Paint()
            ..color = const Color(0xFF94A3B8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round,
        );
      case CharacterHat.flowerCrown:
        for (var i = 0; i < 5; i++) {
          final a = -math.pi / 2 + i * (math.pi / 5);
          final c = headCenter + Offset(math.cos(a) * 22, math.sin(a) * 14 - 22);
          canvas.drawCircle(
            c,
            6,
            Paint()
              ..color = i.isEven
                  ? const Color(0xFFF9A8D4)
                  : const Color(0xFFFDE68A),
          );
          canvas.drawCircle(c, 2.2, Paint()..color = const Color(0xFFF59E0B));
        }
    }
  }

  static void _paintCompanionPet(
    Canvas canvas, {
    required CompanionPet pet,
    required Offset anchor,
    required PhysicsEngine engine,
    required double ambientTime,
    required bool reducedMotion,
    bool polish = true,
  }) {
    final exciting = engine.isWon || engine.comboStreak >= 6;
    final idle = polish && !reducedMotion;
    final hop = reducedMotion
        ? 0.0
        : (exciting
            ? math.sin(ambientTime * 11.0).abs() * 10.0
            : math.sin(ambientTime * (idle ? 3.6 : 3.0)).abs() *
                (idle ? 3.5 : 2.5));
    final sway = idle ? math.sin(ambientTime * 2.1) * 3.0 : 0.0;
    final pos = Offset(anchor.dx + sway, anchor.dy - hop);
    final panicked = engine.messHits >= 8;

    switch (pet) {
      case CompanionPet.none:
        break;
      case CompanionPet.rubberDuck:
        canvas.drawOval(
          Rect.fromCenter(center: pos + const Offset(0, -10), width: 28, height: 18),
          Paint()..color = const Color(0xFFFACC15),
        );
        canvas.drawCircle(pos + const Offset(8, -22), 9, Paint()..color = const Color(0xFFFACC15));
        canvas.drawOval(
          Rect.fromCenter(center: pos + const Offset(17, -21), width: 8, height: 5),
          Paint()..color = const Color(0xFFF97316),
        );
        canvas.drawCircle(pos + const Offset(10, -24), 2, Paint()..color = AppColors.ink);
      case CompanionPet.frog:
        canvas.drawOval(
          Rect.fromCenter(center: pos + const Offset(0, -10), width: 26, height: 18),
          Paint()..color = const Color(0xFF22C55E),
        );
        canvas.drawCircle(pos + const Offset(-5, -20), 4.5, Paint()..color = Colors.white);
        canvas.drawCircle(pos + const Offset(6, -20), 4.5, Paint()..color = Colors.white);
        canvas.drawCircle(pos + const Offset(-5, -20), 2, Paint()..color = AppColors.ink);
        canvas.drawCircle(pos + const Offset(6, -20), 2, Paint()..color = AppColors.ink);
      case CompanionPet.crab:
        final clawSnap = reducedMotion ? 0.0 : math.sin(ambientTime * 8.0) * 3.0;
        canvas.drawOval(
          Rect.fromCenter(center: pos + const Offset(0, -9), width: 28, height: 16),
          Paint()..color = const Color(0xFFEF4444),
        );
        canvas.drawCircle(pos + Offset(-14, -18 + clawSnap), 5, Paint()..color = const Color(0xFFDC2626));
        canvas.drawCircle(pos + Offset(14, -18 - clawSnap), 5, Paint()..color = const Color(0xFFDC2626));
        canvas.drawCircle(pos + const Offset(6, -11), 2.2, Paint()..color = AppColors.ink);
      case CompanionPet.sleepyCat:
        canvas.drawOval(
          Rect.fromCenter(center: pos + const Offset(0, -12), width: 26, height: 22),
          Paint()..color = const Color(0xFFFDE68A),
        );
        canvas.drawCircle(pos + const Offset(6, -24), 10, Paint()..color = const Color(0xFFFDE68A));
        // Cat ears
        canvas.drawPath(
          Path()
            ..moveTo(pos.dx - 1, pos.dy - 31)
            ..lineTo(pos.dx + 2, pos.dy - 40)
            ..lineTo(pos.dx + 6, pos.dy - 32)
            ..close(),
          Paint()..color = const Color(0xFFF59E0B),
        );
        canvas.drawCircle(
          pos + const Offset(9, -25),
          panicked ? 3.5 : 2,
          Paint()..color = panicked ? AppColors.coral : AppColors.ink,
        );
      case CompanionPet.penguin:
        canvas.drawOval(
          Rect.fromCenter(center: pos + const Offset(0, -14), width: 22, height: 28),
          Paint()..color = const Color(0xFF1E293B),
        );
        canvas.drawOval(
          Rect.fromCenter(center: pos + const Offset(0, -12), width: 12, height: 18),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(pos + const Offset(0, -30), 8, Paint()..color = const Color(0xFF1E293B));
        canvas.drawPath(
          Path()
            ..moveTo(pos.dx + 6, pos.dy - 30)
            ..lineTo(pos.dx + 16, pos.dy - 28)
            ..lineTo(pos.dx + 6, pos.dy - 26)
            ..close(),
          Paint()..color = const Color(0xFFF97316),
        );
      case CompanionPet.otter:
        canvas.drawOval(
          Rect.fromCenter(center: pos + const Offset(0, -10), width: 34, height: 16),
          Paint()..color = const Color(0xFF92400E),
        );
        canvas.drawCircle(pos + const Offset(14, -16), 8, Paint()..color = const Color(0xFFB45309));
        canvas.drawCircle(pos + const Offset(16, -18), 1.8, Paint()..color = AppColors.ink);
        canvas.drawCircle(
          pos + const Offset(-2, -16),
          4,
          Paint()..color = const Color(0xFF94A3B8),
        );
      case CompanionPet.pigeon:
        canvas.drawOval(
          Rect.fromCenter(center: pos + const Offset(0, -12), width: 24, height: 16),
          Paint()..color = const Color(0xFF94A3B8),
        );
        canvas.drawCircle(pos + const Offset(10, -20), 7, Paint()..color = const Color(0xFF64748B));
        canvas.drawCircle(pos + const Offset(12, -21), 1.6, Paint()..color = AppColors.ink);
        final peck = reducedMotion ? 0.0 : math.sin(ambientTime * 9.0) * 2.0;
        canvas.drawOval(
          Rect.fromCenter(
              center: pos + Offset(17, -18 + peck), width: 7, height: 3),
          Paint()..color = const Color(0xFFF59E0B),
        );
    }

    if (exciting && !reducedMotion) {
      canvas.drawCircle(
        pos + const Offset(4, -40),
        4,
        Paint()..color = AppColors.coral,
      );
    }
  }
}
