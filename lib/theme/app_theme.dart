import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.hairline,
    required this.accent,
    required this.accentSoft,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;
  final Color hairline;
  final Color accent;
  final Color accentSoft;
}

const AppPalette lightPalette = AppPalette(
  background: Color(0xFFFBFAF7),
  surface: Color(0xFFFFFFFF),
  surfaceMuted: Color(0xFFF3F1EC),
  ink: Color(0xFF1B1A18),
  inkMuted: Color(0xFF6A665E),
  inkFaint: Color(0xFF9B968C),
  hairline: Color(0xFFE6E2D9),
  accent: Color(0xFF5F7A66),
  accentSoft: Color(0xFFEBF0EA),
);

const AppPalette darkPalette = AppPalette(
  background: Color(0xFF121211),
  surface: Color(0xFF1A1A18),
  surfaceMuted: Color(0xFF222220),
  ink: Color(0xFFF3F1EC),
  inkMuted: Color(0xFFA7A29A),
  inkFaint: Color(0xFF75716A),
  hairline: Color(0xFF2B2B28),
  accent: Color(0xFF9CB3A1),
  accentSoft: Color(0xFF20261F),
);

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 40;
  static const double xxl = 64;
  static const double xxxl = 104;
}

class AppRadius {
  static const double sm = 8;
  static const double md = 14;
  static const double lg = 22;
  static const double pill = 999;
}

class AppBreakpoints {
  static const double mobile = 640;
  static const double tablet = 1024;
}

class AppMotion {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration base = Duration(milliseconds: 280);
  static const Curve curve = Curves.easeOutCubic;
}

extension PaletteOf on BuildContext {
  AppPalette get palette =>
      Theme.of(this).brightness == Brightness.dark ? darkPalette : lightPalette;

  bool get isMobile => MediaQuery.sizeOf(this).width < AppBreakpoints.mobile;

  bool get isDesktop => MediaQuery.sizeOf(this).width >= AppBreakpoints.tablet;
}

TextTheme _textTheme(AppPalette palette) {
  final base = GoogleFonts.outfitTextTheme();

  return base
      .copyWith(
        displayLarge: base.displayLarge?.copyWith(
          fontSize: 64,
          height: 1.06,
          fontWeight: FontWeight.w300,
          letterSpacing: -1.8,
        ),
        displayMedium: base.displayMedium?.copyWith(
          fontSize: 48,
          height: 1.1,
          fontWeight: FontWeight.w300,
          letterSpacing: -1.2,
        ),
        displaySmall: base.displaySmall?.copyWith(
          fontSize: 36,
          height: 1.15,
          fontWeight: FontWeight.w300,
          letterSpacing: -0.8,
        ),
        headlineMedium: base.headlineMedium?.copyWith(
          fontSize: 28,
          height: 1.25,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.4,
        ),
        headlineSmall: base.headlineSmall?.copyWith(
          fontSize: 22,
          height: 1.3,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.2,
        ),
        titleLarge: base.titleLarge?.copyWith(
          fontSize: 19,
          height: 1.4,
          fontWeight: FontWeight.w500,
        ),
        titleMedium: base.titleMedium?.copyWith(
          fontSize: 16,
          height: 1.4,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: base.bodyLarge?.copyWith(
          fontSize: 17,
          height: 1.75,
          fontWeight: FontWeight.w400,
          color: palette.inkMuted,
        ),
        bodyMedium: base.bodyMedium?.copyWith(
          fontSize: 15,
          height: 1.7,
          fontWeight: FontWeight.w400,
          color: palette.inkMuted,
        ),
        labelLarge: base.labelLarge?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
        labelSmall: base.labelSmall?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.8,
          color: palette.inkFaint,
        ),
      )
      .apply(bodyColor: palette.ink, displayColor: palette.ink);
}

ThemeData buildAppTheme(Brightness brightness) {
  final palette = brightness == Brightness.dark ? darkPalette : lightPalette;
  final textTheme = _textTheme(palette);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: palette.background,
    canvasColor: palette.background,
    dividerColor: palette.hairline,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textTheme: textTheme,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
    ).copyWith(
      surface: palette.background,
      primary: palette.accent,
      onSurface: palette.ink,
      outline: palette.hairline,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: palette.inkMuted, size: 20),
    ),
    dividerTheme: DividerThemeData(
      color: palette.hairline,
      thickness: 1,
      space: 1,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: palette.ink,
        foregroundColor: palette.background,
        disabledBackgroundColor: palette.inkFaint,
        disabledForegroundColor: palette.background,
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        textStyle: textTheme.labelLarge,
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.ink,
        side: BorderSide(color: palette.hairline),
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        textStyle: textTheme.labelLarge,
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.inkMuted,
        textStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: const StadiumBorder(),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: palette.inkMuted,
        hoverColor: palette.surfaceMuted,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.ink,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: palette.background,
        height: 1.4,
      ),
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      hintStyle: textTheme.bodyMedium?.copyWith(color: palette.inkFaint),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: palette.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: palette.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: palette.accent, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: Color(0xFFBE5A4A)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: Color(0xFFBE5A4A), width: 1.4),
      ),
      errorStyle: textTheme.bodyMedium?.copyWith(
        fontSize: 13,
        color: const Color(0xFFBE5A4A),
      ),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: palette.inkFaint,
      collapsedIconColor: palette.inkFaint,
      textColor: palette.ink,
      collapsedTextColor: palette.ink,
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
    ),
  );
}
