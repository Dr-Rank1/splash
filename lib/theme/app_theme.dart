import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/economy_config.dart';
import '../ui/tokens/splash_tokens.dart';

/// Splash Glass light-palette aliases so existing call sites inherit the new look.
/// Prefer `context.tokens` for new UI; these statics stay for painters & legacy widgets.
class AppColors {
  AppColors._();

  // Surfaces (Splash Glass light)
  static const Color canvas = Color(0xFFEAF6FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFD4E6F5);
  static const Color border = Color(0xFFD4E6F5);
  static const Color borderLip = Color(0xFF0B6FD6);

  // Inks
  static const Color ink = Color(0xFF0F2A47);
  static const Color inkSecondary = Color(0xFF54708C);
  static const Color inkMuted = Color(0xFF54708C);

  // Accents
  static const Color azure = Color(0xFF1E9BFF);
  static const Color azureLip = Color(0xFF0B6FD6);
  static const Color gold = Color(0xFFFFC53D);
  static const Color goldLip = Color(0xFFE8960C);
  static const Color mint = Color(0xFF35D399);
  static const Color mintLip = Color(0xFF27E0D0);
  static const Color coral = Color(0xFFFF6B6B);
  static const Color coralLip = Color(0xFFE0445A);
  static const Color violet = Color(0xFF8B6CFF);
  static const Color violetLip = Color(0xFF8B6CFF);

  // Stream & water rendering colors (gameplay — unchanged feel)
  static const Color streamCore = Color(0xFFFDE047);
  static const Color streamEdge = Color(0xFFFFC53D);
  static const Color waterCyan = Color(0xFF27E0D0);
  static const Color waterDeep = Color(0xFF0B6FD6);
}

/// Selectable visual themes for the bathroom worlds.
enum BathroomTheme {
  autoChapter('auto', 'Auto Chapter'),
  sunnyLoft('sunny', 'Sunny Loft'),
  zenSpa('spa', 'Zen Spa'),
  retroDiner('pastel', 'Pastel Arcade'),
  midnightGlow('moonlight', 'Moonlight'),
  nordicWood('nordic', 'Nordic Wood'),
  matchaGarden('matcha', 'Matcha Court'),
  citrusSorbet('citrus', 'Citrus Sorbet'),
  blueprintPaper('blueprint', 'Blueprint'),
  coralReef('coral', 'Coral Reef'),
  inkNoir('noir', 'Ink Noir');

  const BathroomTheme(this.id, this.label);
  final String id;
  final String label;

  int get cost => EconomyConfig.themeCostById(id);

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
      BathroomTheme.coralReef => _coralReef,
      BathroomTheme.inkNoir => _inkNoir,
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

  static const _coralReef = RoomThemePalette(
    theme: BathroomTheme.coralReef,
    wallTop: Color(0xFFFFF5F7),
    wallBottom: Color(0xFFFFE4EC),
    grout: Color(0xFFFBCFE8),
    chairRail: Color(0xFFFB7185),
    floorBase: Color(0xFFFFF1F5),
    floorAlt: Color(0xFFFECDD3),
    baseboard: Color(0xFFE11D48),
    windowSkyTop: Color(0xFF38BDF8),
    windowSkyBottom: Color(0xFFBAE6FD),
    windowFrame: Color(0xFF0E7490),
    sunbeamColor: Color(0xFFFFF7ED),
    matOuter: Color(0xFF14B8A6),
    matInner: Color(0xFF2DD4BF),
    porcelainLight: Color(0xFFFFFFFF),
    porcelainMid: Color(0xFFFCE7F3),
    porcelainShadow: Color(0xFFF9A8D4),
    pajamaPrimary: Color(0xFFFB7185),
    pajamaSecondary: Color(0xFFE11D48),
    isNight: false,
    accent: AppColors.coral,
  );

  static const _inkNoir = RoomThemePalette(
    theme: BathroomTheme.inkNoir,
    wallTop: Color(0xFF1E293B),
    wallBottom: Color(0xFF0F172A),
    grout: Color(0xFF334155),
    chairRail: Color(0xFF64748B),
    floorBase: Color(0xFF111827),
    floorAlt: Color(0xFF1F2937),
    baseboard: Color(0xFF94A3B8),
    windowSkyTop: Color(0xFF312E81),
    windowSkyBottom: Color(0xFF1E1B4B),
    windowFrame: Color(0xFFCBD5E1),
    sunbeamColor: Color(0xFF312E81),
    matOuter: Color(0xFFFBBF24),
    matInner: Color(0xFFF59E0B),
    porcelainLight: Color(0xFFE2E8F0),
    porcelainMid: Color(0xFFCBD5E1),
    porcelainShadow: Color(0xFF94A3B8),
    pajamaPrimary: Color(0xFFE2E8F0),
    pajamaSecondary: Color(0xFF94A3B8),
    isNight: true,
    accent: AppColors.gold,
  );
}

class AppTheme {
  AppTheme._();

  /// Light Splash Glass theme (default).
  static ThemeData build() => buildLight();

  static ThemeData buildLight() => _build(SplashTokens.light());

  static ThemeData buildDark() => _build(SplashTokens.dark());

  static ThemeData _build(SplashTokens tokens) {
    final isDark = tokens.isDark;
    final colorScheme = ColorScheme(
      brightness: tokens.brightness,
      primary: tokens.azure,
      onPrimary: Colors.white,
      secondary: tokens.gold,
      onSecondary: isDark ? tokens.ink : const Color(0xFF0F2A47),
      tertiary: tokens.aqua,
      onTertiary: Colors.white,
      error: tokens.coral,
      onError: Colors.white,
      surface: tokens.surface,
      onSurface: tokens.ink,
      surfaceContainerHighest: tokens.line,
      outline: tokens.line,
    );

    final textTheme = TextTheme(
      displayLarge: tokens.display,
      displayMedium: tokens.h1,
      displaySmall: tokens.h1,
      headlineMedium: tokens.h2,
      headlineSmall: tokens.title,
      titleLarge: tokens.title,
      titleMedium: tokens.label,
      titleSmall: tokens.label,
      bodyLarge: tokens.body,
      bodyMedium: tokens.body,
      bodySmall: tokens.caption,
      labelLarge: tokens.label,
      labelMedium: tokens.label,
      labelSmall: tokens.caption,
    );

    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.radiusMd),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: tokens.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.canvas,
      extensions: [tokens],
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      fontFamily: GoogleFonts.nunito().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.surface,
        foregroundColor: tokens.ink,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: tokens.title,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.gold,
          foregroundColor: const Color(0xFF0F2A47),
          elevation: 0,
          shadowColor: tokens.goldDeep.withValues(alpha: 0.22),
          padding: EdgeInsets.symmetric(
            horizontal: tokens.space4,
            vertical: tokens.space3,
          ),
          textStyle: tokens.label.copyWith(fontWeight: FontWeight.w700),
          minimumSize: const Size(48, 48),
          shape: rounded,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.ink,
          side: BorderSide(color: tokens.line, width: 1.5),
          minimumSize: const Size(48, 48),
          shape: rounded,
          textStyle: tokens.label,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.azure,
          minimumSize: const Size(48, 48),
          textStyle: tokens.label,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.glass,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusSm),
          borderSide: BorderSide(color: tokens.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusSm),
          borderSide: BorderSide(color: tokens.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusSm),
          borderSide: BorderSide(color: tokens.azure, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: tokens.space4,
          vertical: tokens.space3,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: tokens.azure,
        inactiveTrackColor: tokens.line,
        thumbColor: tokens.gold,
        overlayColor: tokens.azure.withValues(alpha: 0.12),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.gold;
          return tokens.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.azure.withValues(alpha: 0.55);
          }
          return tokens.line;
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: tokens.ink,
        unselectedLabelColor: tokens.inkSoft,
        indicatorColor: tokens.azure,
        labelStyle: tokens.label,
        unselectedLabelStyle: tokens.caption,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusLg),
          side: BorderSide(color: tokens.line, width: 1.5),
        ),
        titleTextStyle: tokens.h2,
        contentTextStyle: tokens.body,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(tokens.radiusLg),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.glass,
        selectedColor: tokens.azure.withValues(alpha: 0.18),
        labelStyle: tokens.caption.copyWith(color: tokens.ink),
        side: BorderSide(color: tokens.line),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusPill),
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          side: BorderSide(color: tokens.line),
        ),
      ),
    );
  }
}
