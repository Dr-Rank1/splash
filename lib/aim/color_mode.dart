import 'dart:ui';

import '../theme/app_theme.dart';

/// Color-blind-safe stream/target palette modes.
enum ColorMode {
  normal('normal'),
  deuteranopia('deuteranopia'),
  protanopia('protanopia'),
  tritanopia('tritanopia');

  const ColorMode(this.id);
  final String id;

  static ColorMode fromId(String? id) => ColorMode.values.firstWhere(
        (m) => m.id == id,
        orElse: () => ColorMode.normal,
      );
}

/// Stream / water / target accent colors remapped for [ColorMode].
class ColorModePalette {
  const ColorModePalette({
    required this.streamCore,
    required this.streamEdge,
    required this.waterCyan,
    required this.waterDeep,
    required this.targetAccent,
  });

  final Color streamCore;
  final Color streamEdge;
  final Color waterCyan;
  final Color waterDeep;
  final Color targetAccent;

  static ColorModePalette forMode(ColorMode mode) {
    switch (mode) {
      case ColorMode.normal:
        return const ColorModePalette(
          streamCore: AppColors.streamCore,
          streamEdge: AppColors.streamEdge,
          waterCyan: AppColors.waterCyan,
          waterDeep: AppColors.waterDeep,
          targetAccent: AppColors.azure,
        );
      case ColorMode.deuteranopia:
        // Blue / orange / yellow — avoid red-green reliance.
        return const ColorModePalette(
          streamCore: Color(0xFFFFE066),
          streamEdge: Color(0xFFFF9F1C),
          waterCyan: Color(0xFF4CC9F0),
          waterDeep: Color(0xFF4361EE),
          targetAccent: Color(0xFF3A86FF),
        );
      case ColorMode.protanopia:
        return const ColorModePalette(
          streamCore: Color(0xFFFFF3B0),
          streamEdge: Color(0xFFE09F3E),
          waterCyan: Color(0xFF48CAE4),
          waterDeep: Color(0xFF0077B6),
          targetAccent: Color(0xFF00B4D8),
        );
      case ColorMode.tritanopia:
        return const ColorModePalette(
          streamCore: Color(0xFFFFD6A5),
          streamEdge: Color(0xFFFFADAD),
          waterCyan: Color(0xFFBDB2FF),
          waterDeep: Color(0xFF9B5DE5),
          targetAccent: Color(0xFFF15BB5),
        );
    }
  }
}

/// Haptic intensity preference (extends the old on/off toggle).
enum HapticIntensity {
  off('off'),
  low('low'),
  normal('normal'),
  strong('strong');

  const HapticIntensity(this.id);
  final String id;

  static HapticIntensity fromId(String? id) => HapticIntensity.values.firstWhere(
        (h) => h.id == id,
        orElse: () => HapticIntensity.normal,
      );

  bool get enabled => this != HapticIntensity.off;
}
