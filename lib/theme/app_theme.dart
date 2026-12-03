// Generated from DESIGN.md (atlas-dense-pro-tool) by FlutterGo.
// Re-run: od design-systems flutter-theme atlas-dense-pro-tool --output lib/theme/app_theme.dart
// Display: IBM Plex Mono · Body: IBM Plex Mono
// Wire both themes in main.dart:
//   theme: AppTheme.light(), darkTheme: AppTheme.dark(), themeMode: AppTheme.defaultMode,
//   builder: (context, child) => AppTheme.withSystemUi(context, child!),  // status bar icons per brightness

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../motion/app_motion.dart';
import 'app_colors.dart';

class AppTheme {
  /// The design system is dark-first.
  static const ThemeMode defaultMode = ThemeMode.dark;

  /// Status + nav bar chrome on the light theme: dark icons on a light ground.
  static final SystemUiOverlayStyle systemUiLight = _chrome(AppColors.light, Brightness.light);

  /// Status + nav bar chrome on the dark theme: light icons on a dark ground.
  static final SystemUiOverlayStyle systemUiDark = _chrome(AppColors.dark, Brightness.dark);

  /// Chrome for the design system's own (dark) palette.
  static final SystemUiOverlayStyle systemUi = systemUiDark;

  /// Chrome for a theme brightness (AppBarTheme.systemOverlayStyle uses it).
  static SystemUiOverlayStyle systemUiFor(Brightness brightness) =>
      brightness == Brightness.dark ? systemUiDark : systemUiLight;

  /// Chrome for the current theme. Screens without an AppBar (splash,
  /// full-bleed media) get it from [withSystemUi]; wire it once in main.dart:
  ///   MaterialApp.router(..., builder: (context, child) => AppTheme.withSystemUi(context, child!))
  static SystemUiOverlayStyle systemUiOf(BuildContext context) =>
      systemUiFor(Theme.of(context).brightness);

  /// Wraps [child] so status / nav bar icons follow the current theme brightness.
  static Widget withSystemUi(BuildContext context, Widget child) =>
      AnnotatedRegion<SystemUiOverlayStyle>(value: systemUiOf(context), child: child);

  static SystemUiOverlayStyle _chrome(AppColors colors, Brightness brightness) {
    final icons = brightness == Brightness.dark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: colors.background,
      statusBarIconBrightness: icons,
      // iOS: the brightness of the bar's background, not its icons.
      statusBarBrightness: brightness,
      systemNavigationBarColor: colors.background,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarDividerColor: const Color(0x00000000),
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.primaryContainer,
      onPrimaryContainer: colors.onPrimaryContainer,
      secondary: colors.secondary,
      onSecondary: colors.onSecondary,
      secondaryContainer: colors.secondaryContainer,
      onSecondaryContainer: colors.onSecondaryContainer,
      tertiary: colors.tertiary,
      onTertiary: colors.onTertiary,
      tertiaryContainer: colors.tertiaryContainer,
      onTertiaryContainer: colors.onTertiaryContainer,
      error: colors.danger,
      onError: colors.onDanger,
      errorContainer: colors.dangerContainer,
      onErrorContainer: colors.onDangerContainer,
      surface: colors.surface,
      onSurface: colors.ink,
      onSurfaceVariant: colors.onSurfaceVariant,
      surfaceDim: colors.surfaceDim,
      surfaceBright: colors.surfaceBright,
      surfaceContainerLowest: colors.surfaceContainerLowest,
      surfaceContainerLow: colors.surfaceContainerLow,
      surfaceContainer: colors.surfaceContainer,
      surfaceContainerHigh: colors.surfaceContainerHigh,
      surfaceContainerHighest: colors.surfaceContainerHighest,
      outline: colors.outline,
      outlineVariant: colors.line,
      inverseSurface: colors.inverseSurface,
      onInverseSurface: colors.onInverseSurface,
      inversePrimary: colors.inversePrimary,
      shadow: colors.shadow,
      scrim: colors.scrim,
      surfaceTint: colors.primary,
    );
    final base = ThemeData(brightness: brightness, useMaterial3: true).textTheme;
    final text = GoogleFonts.figtreeTextTheme(base).apply(
      bodyColor: colors.ink,
      displayColor: colors.ink,
    );
    TextStyle display(TextStyle? style, FontWeight weight) =>
        GoogleFonts.figtree(textStyle: style).copyWith(fontWeight: weight);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      // Platform page transitions; keep when restyling the theme.
      pageTransitionsTheme: AppMotion.pageTransitions,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      textTheme: text.copyWith(
        displayLarge: display(text.displayLarge, FontWeight.w700),
        displayMedium: display(text.displayMedium, FontWeight.w700),
        displaySmall: display(text.displaySmall, FontWeight.w700),
        headlineLarge: display(text.headlineLarge, FontWeight.w700),
        headlineMedium: display(text.headlineMedium, FontWeight.w700),
        headlineSmall: display(text.headlineSmall, FontWeight.w700),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        bodyLarge: text.bodyLarge?.copyWith(fontSize: 16, height: 1.45),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.45),
        bodySmall: text.bodySmall?.copyWith(color: colors.muted),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colors.background,
        foregroundColor: colors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: systemUiFor(brightness),
      ),
      dividerTheme: DividerThemeData(color: colors.line, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
      // Text in the brand colour must use primaryText (>= 4.5:1), not primary.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colors.primaryText),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.ink,
          side: BorderSide(color: colors.line),
          minimumSize: const Size(44, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
    );
  }
}
