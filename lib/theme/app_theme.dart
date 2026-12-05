import 'package:flutter/material.dart';

/// Bright daylight porcelain & sky-azure UI design tokens for Splash!
class AppColors {
  AppColors._();

  // Bright whitespace-first surfaces
  static const Color canvas = Color(0xFFF3F6FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFEAF0F7);
  static const Color border = Color(0xFFD5DFEC);
  static const Color borderLip = Color(0xFFBCCAE0);

  // Crisp readable inks
  static const Color ink = Color(0xFF0F172A);
  static const Color inkSecondary = Color(0xFF475569);
  static const Color inkMuted = Color(0xFF8A99B2);

  // Tactile arcade accents
  static const Color azure = Color(0xFF0EA5E9);
  static const Color azureLip = Color(0xFF0284C7);
  static const Color gold = Color(0xFFF59E0B);
  static const Color goldLip = Color(0xFFD97706);
  static const Color mint = Color(0xFF10B981);
  static const Color mintLip = Color(0xFF059669);
  static const Color coral = Color(0xFFEF4444);
  static const Color coralLip = Color(0xFFDC2626);
  static const Color violet = Color(0xFF6366F1);
  static const Color violetLip = Color(0xFF4F46E5);

  // Stream & water rendering colors
  static const Color streamCore = Color(0xFFFDE047);
  static const Color streamEdge = Color(0xFFF59E0B);
  static const Color waterCyan = Color(0xFF38BDF8);
  static const Color waterDeep = Color(0xFF0284C7);
}

/// Selectable visual themes for the bathroom worlds.
enum BathroomTheme {
  autoChapter('auto', 'Auto Chapter', cost: 0),
  sunnyLoft('sunny', 'Sunny Loft', cost: 0),
  zenSpa('spa', 'Zen Spa', cost: 0),
  retroDiner('pastel', 'Pastel Arcade', cost: 0),
  midnightGlow('moonlight', 'Moonlight', cost: 0),
  nordicWood('nordic', 'Nordic Wood', cost: 25),
  matchaGarden('matcha', 'Matcha Court', cost: 25),
  citrusSorbet('citrus', 'Citrus Sorbet', cost: 30),
  blueprintPaper('blueprint', 'Blueprint', cost: 35);

  const BathroomTheme(this.id, this.label, {required this.cost});
  final String id;
  final String label;
  final int cost;

  bool get isStarterFree => cost == 0;

  static BathroomTheme fromId(String? id) {
    if (id == 'midnight') return BathroomTheme.midnightGlow;
    return BathroomTheme.values.firstWhere(
      (t) => t.id == id,
      orElse: () => BathroomTheme.autoChapter,
    );
  }
}

/// Concrete palette & prop configuration for a bathroom environment.
class RoomThemePalette {
  const RoomThemePalette({
    required this.theme,
    required this.wallTop,
    required this.wallBottom,
    required this.grout,
    required this.chairRail,
    required this.floorBase,
    required this.floorAlt,
    required this.baseboard,
    required this.windowSkyTop,
    required this.windowSkyBottom,
    required this.windowFrame,
    required this.sunbeamColor,
    required this.matOuter,
    required this.matInner,
    required this.porcelainLight,
    required this.porcelainMid,
    required this.porcelainShadow,
    required this.pajamaPrimary,
    required this.pajamaSecondary,
    required this.isNight,
    required this.accent,
  });

  final BathroomTheme theme;
  final Color wallTop;
  final Color wallBottom;
  final Color grout;
  final Color chairRail;
  final Color floorBase;
  final Color floorAlt;
  final Color baseboard;
  final Color windowSkyTop;
  final Color windowSkyBottom;
  final Color windowFrame;
  final Color sunbeamColor;
  final Color matOuter;
  final Color matInner;
  final Color porcelainLight;
  final Color porcelainMid;
  final Color porcelainShadow;
  final Color pajamaPrimary;
  final Color pajamaSecondary;
  final bool isNight;
  final Color accent;

  static RoomThemePalette resolve(BathroomTheme selected, int levelIndex) {
    final effective = selected == BathroomTheme.autoChapter
        ? chapterThemeForLevel(levelIndex)
        : selected;
    return switch (effective) {
      BathroomTheme.sunnyLoft || BathroomTheme.autoChapter => _sunnyLoft,
      BathroomTheme.zenSpa => _zenSpa,
      BathroomTheme.retroDiner => _retroDiner,
      BathroomTheme.midnightGlow => _midnightGlow,
      BathroomTheme.nordicWood => _nordicWood,
      BathroomTheme.matchaGarden => _matchaGarden,
      BathroomTheme.citrusSorbet => _citrusSorbet,
      BathroomTheme.blueprintPaper => _blueprintPaper,
    };
  }

  static BathroomTheme chapterThemeForLevel(int levelIndex) {
    if (levelIndex <= 4) return BathroomTheme.sunnyLoft;
    if (levelIndex <= 8) return BathroomTheme.zenSpa;
    if (levelIndex <= 12) return BathroomTheme.retroDiner;
    return BathroomTheme.midnightGlow;
  }

  static const _sunnyLoft = RoomThemePalette(
    theme: BathroomTheme.sunnyLoft,
    wallTop: Color(0xFFFFFFFF),
    wallBottom: Color(0xFFF1F5F9),
    grout: Color(0xFFE2E8F0),
    chairRail: Color(0xFFCBD5E1),
    floorBase: Color(0xFFF8FAFC),
    floorAlt: Color(0xFFE2ECF6),
    baseboard: Color(0xFFCBD5E1),
    windowSkyTop: Color(0xFF38BDF8),
    windowSkyBottom: Color(0xFFBAE6FD),
    windowFrame: Color(0xFFCBD5E1),
    sunbeamColor: Color(0xFFFFFBEB),
    matOuter: Color(0xFF0EA5E9),
    matInner: Color(0xFF38BDF8),
    porcelainLight: Color(0xFFFFFFFF),
    porcelainMid: Color(0xFFE2E8F0),
    porcelainShadow: Color(0xFFCBD5E1),
    pajamaPrimary: Color(0xFF38BDF8),
    pajamaSecondary: Color(0xFF0284C7),
    isNight: false,
    accent: AppColors.azure,
  );

  static const _zenSpa = RoomThemePalette(
    theme: BathroomTheme.zenSpa,
    wallTop: Color(0xFFFAF8F5),
    wallBottom: Color(0xFFF1ECE1),
    grout: Color(0xFFE5DEC9),
    chairRail: Color(0xFFD4B483),
    floorBase: Color(0xFFEFECE6),
    floorAlt: Color(0xFFE2DDD2),
    baseboard: Color(0xFFC7A876),
    windowSkyTop: Color(0xFF6EE7B7),
    windowSkyBottom: Color(0xFFD1FAE5),
    windowFrame: Color(0xFFB68F5A),
    sunbeamColor: Color(0xFFECFDF5),
    matOuter: Color(0xFF10B981),
    matInner: Color(0xFF34D399),
    porcelainLight: Color(0xFFFFFFFF),
    porcelainMid: Color(0xFFE7E5E4),
    porcelainShadow: Color(0xFFD6D3D1),
    pajamaPrimary: Color(0xFF10B981),
    pajamaSecondary: Color(0xFF059669),
    isNight: false,
    accent: AppColors.mint,
  );

  static const _retroDiner = RoomThemePalette(
    theme: BathroomTheme.retroDiner,
    wallTop: Color(0xFFFFFBFB),
    wallBottom: Color(0xFFFDF2F8),
    grout: Color(0xFFFBCFE8),
    chairRail: Color(0xFFFB7185),
    floorBase: Color(0xFFFFFFFF),
    floorAlt: Color(0xFFCCFBF1),
    baseboard: Color(0xFFF472B6),
    windowSkyTop: Color(0xFFFDA4AF),
    windowSkyBottom: Color(0xFFFEF08A),
    windowFrame: Color(0xFF94A3B8),
    sunbeamColor: Color(0xFFFFF1F2),
    matOuter: Color(0xFFF43F5E),
    matInner: Color(0xFFFB7185),
    porcelainLight: Color(0xFFFFFFFF),
    porcelainMid: Color(0xFFE2E8F0),
    porcelainShadow: Color(0xFFCBD5E1),
    pajamaPrimary: Color(0xFFFB7185),
    pajamaSecondary: Color(0xFFE11D48),
    isNight: false,
    accent: AppColors.coral,
  );

  static const _midnightGlow = RoomThemePalette(
    theme: BathroomTheme.midnightGlow,
    wallTop: Color(0xFF1E293B),
    wallBottom: Color(0xFF334155),
    grout: Color(0xFF172033),
    chairRail: Color(0xFF475569),
    floorBase: Color(0xFF283548),
    floorAlt: Color(0xFF334155),
    baseboard: Color(0xFF0F172A),
    windowSkyTop: Color(0xFF0F172A),
    windowSkyBottom: Color(0xFF1E3A8A),
    windowFrame: Color(0xFF475569),
    sunbeamColor: Color(0xFF93C5FD),
    matOuter: Color(0xFF6366F1),
    matInner: Color(0xFF818CF8),
    porcelainLight: Color(0xFFF8FAFC),
    porcelainMid: Color(0xFFE2E8F0),
    porcelainShadow: Color(0xFF94A3B8),
    pajamaPrimary: Color(0xFF6366F1),
    pajamaSecondary: Color(0xFF4F46E5),
    isNight: true,
    accent: AppColors.violet,
  );

  static const _nordicWood = RoomThemePalette(
    theme: BathroomTheme.nordicWood,
    wallTop: Color(0xFFFCFAF7),
    wallBottom: Color(0xFFF5EFE6),
    grout: Color(0xFFE7D8C3),
    chairRail: Color(0xFFD6B88C),
    floorBase: Color(0xFFF3EBDF),
    floorAlt: Color(0xFFE9DCC9),
    baseboard: Color(0xFFC49E6C),
    windowSkyTop: Color(0xFF7DD3FC),
    windowSkyBottom: Color(0xFFE0F2FE),
    windowFrame: Color(0xFFB08959),
    sunbeamColor: Color(0xFFFFFBEB),
    matOuter: Color(0xFFD97706),
    matInner: Color(0xFFF59E0B),
    porcelainLight: Color(0xFFFFFFFF),
    porcelainMid: Color(0xFFF1ECE4),
    porcelainShadow: Color(0xFFD6CEC2),
    pajamaPrimary: Color(0xFFD97706),
    pajamaSecondary: Color(0xFFB45309),
    isNight: false,
    accent: AppColors.goldLip,
  );

  static const _matchaGarden = RoomThemePalette(
    theme: BathroomTheme.matchaGarden,
    wallTop: Color(0xFFFAFDF9),
    wallBottom: Color(0xFFECF6EC),
    grout: Color(0xFFD4EAD4),
    chairRail: Color(0xFF86EFAC),
    floorBase: Color(0xFFF3FBF4),
    floorAlt: Color(0xFFDCFCE7),
    baseboard: Color(0xFF4ADE80),
    windowSkyTop: Color(0xFF6EE7B7),
    windowSkyBottom: Color(0xFFECFDF5),
    windowFrame: Color(0xFF34D399),
    sunbeamColor: Color(0xFFF0FDF4),
    matOuter: Color(0xFF16A34A),
    matInner: Color(0xFF4ADE80),
    porcelainLight: Color(0xFFFFFFFF),
    porcelainMid: Color(0xFFE2EFE5),
    porcelainShadow: Color(0xFFC6DFCD),
    pajamaPrimary: Color(0xFF22C55E),
    pajamaSecondary: Color(0xFF15803D),
    isNight: false,
    accent: AppColors.mint,
  );

  static const _citrusSorbet = RoomThemePalette(
    theme: BathroomTheme.citrusSorbet,
    wallTop: Color(0xFFFFFDF8),
    wallBottom: Color(0xFFFFF4E0),
    grout: Color(0xFFFDE6C2),
    chairRail: Color(0xFFFDBA74),
    floorBase: Color(0xFFFFFAF0),
    floorAlt: Color(0xFFFFEDD5),
    baseboard: Color(0xFFFB923C),
    windowSkyTop: Color(0xFFFDE047),
    windowSkyBottom: Color(0xFFFFF7ED),
    windowFrame: Color(0xFFF59E0B),
    sunbeamColor: Color(0xFFFEF9C3),
    matOuter: Color(0xFFEA580C),
    matInner: Color(0xFFFB923C),
    porcelainLight: Color(0xFFFFFFFF),
    porcelainMid: Color(0xFFFCECD9),
    porcelainShadow: Color(0xFFEAD4BC),
    pajamaPrimary: Color(0xFFFB923C),
    pajamaSecondary: Color(0xFFEA580C),
    isNight: false,
    accent: AppColors.gold,
  );

  static const _blueprintPaper = RoomThemePalette(
    theme: BathroomTheme.blueprintPaper,
    wallTop: Color(0xFFFFFFFF),
    wallBottom: Color(0xFFEEF6FF),
    grout: Color(0xFFBFDBFE),
    chairRail: Color(0xFF3B82F6),
    floorBase: Color(0xFFF8FBFF),
    floorAlt: Color(0xFFDBEAFE),
    baseboard: Color(0xFF2563EB),
    windowSkyTop: Color(0xFF60A5FA),
    windowSkyBottom: Color(0xFFEFF6FF),
    windowFrame: Color(0xFF2563EB),
    sunbeamColor: Color(0xFFE0F2FE),
    matOuter: Color(0xFF2563EB),
    matInner: Color(0xFF60A5FA),
    porcelainLight: Color(0xFFFFFFFF),
    porcelainMid: Color(0xFFE0ECFA),
    porcelainShadow: Color(0xFFBFD4EC),
    pajamaPrimary: Color(0xFF2563EB),
    pajamaSecondary: Color(0xFF1D4ED8),
    isNight: false,
    accent: AppColors.azureLip,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData build() {
    const colorScheme = ColorScheme.light(
      primary: AppColors.azure,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      onSecondary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      error: AppColors.coral,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.canvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.6,
          color: AppColors.ink,
        ),
        headlineMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          color: AppColors.ink,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.inkSecondary,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: AppColors.inkSecondary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.azure,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
