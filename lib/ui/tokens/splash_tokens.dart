import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Splash Glass design tokens exposed as a [ThemeExtension].
@immutable
class SplashTokens extends ThemeExtension<SplashTokens> {
  const SplashTokens({
    required this.brightness,
    required this.canvas,
    required this.surface,
    required this.glass,
    required this.glassBorder,
    required this.ink,
    required this.inkSoft,
    required this.line,
    required this.azure,
    required this.azureDeep,
    required this.aqua,
    required this.gold,
    required this.goldDeep,
    required this.mint,
    required this.coral,
    required this.violet,
    required this.heroGradient,
    required this.rewardGradient,
    required this.nightGradient,
    required this.dangerGradient,
    required this.space1,
    required this.space2,
    required this.space3,
    required this.space4,
    required this.space5,
    required this.space6,
    required this.space7,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusPill,
    required this.durationFast,
    required this.durationNormal,
    required this.durationSlow,
    required this.durationDeliberate,
    required this.easeOutCubic,
    required this.easeOutBack,
    required this.display,
    required this.h1,
    required this.h2,
    required this.title,
    required this.body,
    required this.label,
    required this.caption,
    required this.shadowColored,
  });

  final Brightness brightness;
  final Color canvas;
  final Color surface;
  final Color glass;
  final Color glassBorder;
  final Color ink;
  final Color inkSoft;
  final Color line;
  final Color azure;
  final Color azureDeep;
  final Color aqua;
  final Color gold;
  final Color goldDeep;
  final Color mint;
  final Color coral;
  final Color violet;
  final LinearGradient heroGradient;
  final LinearGradient rewardGradient;
  final LinearGradient nightGradient;
  final LinearGradient dangerGradient;
  final double space1; // 4
  final double space2; // 8
  final double space3; // 12
  final double space4; // 16
  final double space5; // 24
  final double space6; // 32
  final double space7; // 48
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusPill;
  final Duration durationFast;
  final Duration durationNormal;
  final Duration durationSlow;
  final Duration durationDeliberate;
  final Curve easeOutCubic;
  final Curve easeOutBack;
  final TextStyle display;
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle title;
  final TextStyle body;
  final TextStyle label;
  final TextStyle caption;
  final List<BoxShadow> Function(Color accent) shadowColored;

  bool get isDark => brightness == Brightness.dark;

  static TextStyle _fredoka(
    double size,
    FontWeight weight,
    Color color,
  ) =>
      GoogleFonts.fredoka(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: -0.2,
      );

  static TextStyle _nunito(
    double size,
    FontWeight weight,
    Color color, {
    bool tabular = false,
  }) =>
      GoogleFonts.nunito(
        fontSize: size,
        fontWeight: weight,
        color: color,
        fontFeatures: tabular
            ? const [FontFeature.tabularFigures()]
            : null,
      );

  static SplashTokens light() {
    const ink = Color(0xFF0F2A47);
    const inkSoft = Color(0xFF54708C);
    const azure = Color(0xFF1E9BFF);
    const azureDeep = Color(0xFF0B6FD6);
    const aqua = Color(0xFF27E0D0);
    const gold = Color(0xFFFFC53D);
    const goldDeep = Color(0xFFE8960C);
    const coral = Color(0xFFFF6B6B);
    return SplashTokens(
      brightness: Brightness.light,
      canvas: const Color(0xFFEAF6FF),
      surface: const Color(0xFFFFFFFF),
      glass: const Color(0xB8FFFFFF), // white @72%
      glassBorder: const Color(0x99FFFFFF), // white @60%
      ink: ink,
      inkSoft: inkSoft,
      line: const Color(0xFFD4E6F5),
      azure: azure,
      azureDeep: azureDeep,
      aqua: aqua,
      gold: gold,
      goldDeep: goldDeep,
      mint: const Color(0xFF35D399),
      coral: coral,
      violet: const Color(0xFF8B6CFF),
      heroGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [azure, aqua],
      ),
      rewardGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [gold, goldDeep],
      ),
      nightGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0B1B33), Color(0xFF1B2F63)],
      ),
      dangerGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [coral, Color(0xFFE0445A)],
      ),
      space1: 4,
      space2: 8,
      space3: 12,
      space4: 16,
      space5: 24,
      space6: 32,
      space7: 48,
      radiusSm: 12,
      radiusMd: 20,
      radiusLg: 28,
      radiusPill: 999,
      durationFast: const Duration(milliseconds: 120),
      durationNormal: const Duration(milliseconds: 200),
      durationSlow: const Duration(milliseconds: 320),
      durationDeliberate: const Duration(milliseconds: 500),
      easeOutCubic: Curves.easeOutCubic,
      easeOutBack: Curves.easeOutBack,
      display: _fredoka(44, FontWeight.w700, ink),
      h1: _fredoka(32, FontWeight.w700, ink),
      h2: _fredoka(24, FontWeight.w600, ink),
      title: _fredoka(20, FontWeight.w600, ink),
      body: _nunito(16, FontWeight.w600, inkSoft),
      label: _nunito(14, FontWeight.w700, ink),
      caption: _nunito(12, FontWeight.w600, inkSoft, tabular: true),
      shadowColored: (accent) => [
        BoxShadow(
          color: accent.withValues(alpha: 0.22),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  static SplashTokens dark() {
    const ink = Color(0xFFEAF4FF);
    const inkSoft = Color(0xFF9FB6D0);
    const azure = Color(0xFF4DB3FF);
    const azureDeep = Color(0xFF1E9BFF);
    const aqua = Color(0xFF4AF0E2);
    const gold = Color(0xFFFFD56A);
    const goldDeep = Color(0xFFFFC53D);
    const coral = Color(0xFFFF8585);
    return SplashTokens(
      brightness: Brightness.dark,
      canvas: const Color(0xFF08162B),
      surface: const Color(0xFF11284A),
      glass: const Color(0xB811284A),
      glassBorder: const Color(0x66EAF4FF),
      ink: ink,
      inkSoft: inkSoft,
      line: const Color(0xFF1E3A63),
      azure: azure,
      azureDeep: azureDeep,
      aqua: aqua,
      gold: gold,
      goldDeep: goldDeep,
      mint: const Color(0xFF4DE0B0),
      coral: coral,
      violet: const Color(0xFFA78BFF),
      heroGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [azure, aqua],
      ),
      rewardGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [gold, goldDeep],
      ),
      nightGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0B1B33), Color(0xFF1B2F63)],
      ),
      dangerGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [coral, Color(0xFFE0445A)],
      ),
      space1: 4,
      space2: 8,
      space3: 12,
      space4: 16,
      space5: 24,
      space6: 32,
      space7: 48,
      radiusSm: 12,
      radiusMd: 20,
      radiusLg: 28,
      radiusPill: 999,
      durationFast: const Duration(milliseconds: 120),
      durationNormal: const Duration(milliseconds: 200),
      durationSlow: const Duration(milliseconds: 320),
      durationDeliberate: const Duration(milliseconds: 500),
      easeOutCubic: Curves.easeOutCubic,
      easeOutBack: Curves.easeOutBack,
      display: _fredoka(44, FontWeight.w700, ink),
      h1: _fredoka(32, FontWeight.w700, ink),
      h2: _fredoka(24, FontWeight.w600, ink),
      title: _fredoka(20, FontWeight.w600, ink),
      body: _nunito(16, FontWeight.w600, inkSoft),
      label: _nunito(14, FontWeight.w700, ink),
      caption: _nunito(12, FontWeight.w600, inkSoft, tabular: true),
      shadowColored: (accent) => [
        BoxShadow(
          color: accent.withValues(alpha: 0.28),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  /// Duration that collapses to zero when [reducedMotion] is true.
  Duration motion(Duration d, {required bool reducedMotion}) =>
      reducedMotion ? Duration.zero : d;

  @override
  SplashTokens copyWith({
    Brightness? brightness,
    Color? canvas,
    Color? surface,
    Color? glass,
    Color? glassBorder,
    Color? ink,
    Color? inkSoft,
    Color? line,
    Color? azure,
    Color? azureDeep,
    Color? aqua,
    Color? gold,
    Color? goldDeep,
    Color? mint,
    Color? coral,
    Color? violet,
    LinearGradient? heroGradient,
    LinearGradient? rewardGradient,
    LinearGradient? nightGradient,
    LinearGradient? dangerGradient,
    TextStyle? display,
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
  }) {
    return SplashTokens(
      brightness: brightness ?? this.brightness,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      glass: glass ?? this.glass,
      glassBorder: glassBorder ?? this.glassBorder,
      ink: ink ?? this.ink,
      inkSoft: inkSoft ?? this.inkSoft,
      line: line ?? this.line,
      azure: azure ?? this.azure,
      azureDeep: azureDeep ?? this.azureDeep,
      aqua: aqua ?? this.aqua,
      gold: gold ?? this.gold,
      goldDeep: goldDeep ?? this.goldDeep,
      mint: mint ?? this.mint,
      coral: coral ?? this.coral,
      violet: violet ?? this.violet,
      heroGradient: heroGradient ?? this.heroGradient,
      rewardGradient: rewardGradient ?? this.rewardGradient,
      nightGradient: nightGradient ?? this.nightGradient,
      dangerGradient: dangerGradient ?? this.dangerGradient,
      space1: space1,
      space2: space2,
      space3: space3,
      space4: space4,
      space5: space5,
      space6: space6,
      space7: space7,
      radiusSm: radiusSm,
      radiusMd: radiusMd,
      radiusLg: radiusLg,
      radiusPill: radiusPill,
      durationFast: durationFast,
      durationNormal: durationNormal,
      durationSlow: durationSlow,
      durationDeliberate: durationDeliberate,
      easeOutCubic: easeOutCubic,
      easeOutBack: easeOutBack,
      display: display ?? this.display,
      h1: h1 ?? this.h1,
      h2: h2 ?? this.h2,
      title: title ?? this.title,
      body: body ?? this.body,
      label: label ?? this.label,
      caption: caption ?? this.caption,
      shadowColored: shadowColored,
    );
  }

  @override
  SplashTokens lerp(ThemeExtension<SplashTokens>? other, double t) {
    if (other is! SplashTokens) return this;
    if (t < 0.5) return this;
    return other;
  }
}

/// Convenient access: `context.tokens`.
extension SplashTokensX on BuildContext {
  SplashTokens get tokens =>
      Theme.of(this).extension<SplashTokens>() ?? SplashTokens.light();
}
