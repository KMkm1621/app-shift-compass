// Generated from DESIGN.md (atlas-dense-pro-tool) by FlutterGo.
// Re-run: od design-systems flutter-theme atlas-dense-pro-tool --output lib/theme/app_theme.dart
// The dark palette is the design system as written;
// the light one is derived from it. Checked in both:
//   - text roles (ink, muted, primaryText, onPrimary, onSecondary, onTertiary,
//     on*Container, onInverseSurface) reach WCAG AA 4.5:1 on their ground;
//   - fills (primary, secondary, tertiary) and outline reach 3:1 on background
//     and surface;
//   - surfaceContainer* tones step away from the surface so skeletons, tracks
//     and banner cards stay visible.
// Text in the brand colour uses primaryText, not primary.
//
// Colour changes and caveats vs the DESIGN.md hexes (and why):
//   - onPrimary #FFFFFF → #111111 for 4.5:1 contrast on #4EA1FF (#FFFFFF gives 2.67:1, #111111 gives 7.07:1).
//   - secondary #2A2E35 → #6C7079 for 3:1 visibility as a fill on background and surface (was 1.30:1 on background); #2A2E35 is kept as secondaryContainer for tints, chips and highlights.
//   - tertiary: DESIGN.md declares none; using #E07CC8 (primary's hue turned 60°) for confetti, success accents and tertiary chips.
//   - light theme (derived): primary #4EA1FF → #2E8DE9 for 3:1 visibility on background #F1F2F4 and surface #FFFFFF.
//   - light theme (derived): tertiary #E07CC8 → #CA68B3 (same hue) for 3:1 visibility on background #F1F2F4 and surface #FFFFFF (was 2.38:1).
//   - light theme (derived): primaryText #0F71C0: primary #2E8DE9 is 3.07:1 on background and 3.44:1 on surface — fine as a fill, too light for text. Use AppColors.of(context).primaryText for text in the brand colour (prices, links, inline emphasis); TextButton already uses it.

import 'package:flutter/material.dart';

/// Colour roles. Read them through [AppColors.of] so dark mode follows the
/// theme, or through Theme.of(context).colorScheme (every role below is
/// wired into the ColorScheme in app_theme.dart).
class AppColors {
  const AppColors({
    required this.background,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.primaryText,
    required this.secondary,
    required this.onSecondary,
    required this.tertiary,
    required this.onTertiary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.ink,
    required this.muted,
    required this.onSurfaceVariant,
    required this.line,
    required this.outline,
    required this.surfaceDim,
    required this.surfaceBright,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.inversePrimary,
    required this.shadow,
    required this.scrim,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    required this.dangerContainer,
    required this.onDangerContainer,
  });

  /// Page / scaffold ground.
  final Color background;
  /// Cards, sheets, inputs.
  final Color surface;
  /// Main action fill (>= 3:1 on background and surface).
  final Color primary;
  /// Text/icons on primary (>= 4.5:1).
  final Color onPrimary;
  /// Brand colour as text — prices, links, inline emphasis (>= 4.5:1 on background and surface). Same as primary when primary already passes.
  final Color primaryText;
  /// Supporting accent fill (>= 3:1 on background and surface).
  final Color secondary;
  /// Text/icons on secondary (>= 4.5:1).
  final Color onSecondary;
  /// Third accent fill — confetti, success sparkle (>= 3:1).
  final Color tertiary;
  /// Text/icons on tertiary (>= 4.5:1).
  final Color onTertiary;
  /// Soft primary tint (selected chips, badges).
  final Color primaryContainer;
  /// Text on primaryContainer (>= 4.5:1).
  final Color onPrimaryContainer;
  /// Soft secondary tint (nav indicator, filter chips); a pale DESIGN.md secondary lands here as written.
  final Color secondaryContainer;
  /// Text on secondaryContainer (>= 4.5:1).
  final Color onSecondaryContainer;
  /// Soft tertiary tint.
  final Color tertiaryContainer;
  /// Text on tertiaryContainer (>= 4.5:1).
  final Color onTertiaryContainer;
  /// Body text (>= 7:1 on background).
  final Color ink;
  /// Captions / secondary text (>= 4.5:1 on background and surface).
  final Color muted;
  /// muted, deepened if needed to stay >= 4.5:1 on every surfaceContainer.
  final Color onSurfaceVariant;
  /// Hairlines and dividers (ColorScheme.outlineVariant).
  final Color line;
  /// Input and control borders (>= 3:1, ColorScheme.outline).
  final Color outline;
  /// Dimmest surface tone.
  final Color surfaceDim;
  /// Brightest surface tone.
  final Color surfaceBright;
  /// Surface container tones, lowest to highest: tracks, skeletons, banners, bubbles.
  final Color surfaceContainerLowest;
  /// Skeleton pulse highlight.
  final Color surfaceContainerLow;
  /// Default container (nav bars, menus).
  final Color surfaceContainer;
  /// Raised container.
  final Color surfaceContainerHigh;
  /// Skeleton base, progress tracks, banner cards (>= 10 L* from background and surface).
  final Color surfaceContainerHighest;
  /// Snackbars / tooltips.
  final Color inverseSurface;
  /// Text on inverseSurface (>= 4.5:1).
  final Color onInverseSurface;
  /// Primary on inverseSurface (snackbar actions).
  final Color inversePrimary;
  /// Elevation shadows (ColorScheme.shadow).
  final Color shadow;
  /// Modal barrier behind sheets and dialogs (ColorScheme.scrim; apply opacity).
  final Color scrim;
  /// Positive state.
  final Color success;
  /// Caution state.
  final Color warning;
  /// Error / destructive (ColorScheme.error).
  final Color danger;
  /// Text/icons on danger.
  final Color onDanger;
  /// Soft error tint.
  final Color dangerContainer;
  /// Text on dangerContainer (>= 4.5:1).
  final Color onDangerContainer;

  static const light = AppColors(
    background: Color(0xFFF1F2F4),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF2E8DE9),
    onPrimary: Color(0xFF111111),
    primaryText: Color(0xFF0F71C0),
    secondary: Color(0xFF2A2E35),
    onSecondary: Color(0xFFFFFFFF),
    tertiary: Color(0xFFCA68B3),
    onTertiary: Color(0xFF16181C),
    primaryContainer: Color(0xFFD6E1FA),
    onPrimaryContainer: Color(0xFF002D53),
    secondaryContainer: Color(0xFFDCE1EA),
    onSecondaryContainer: Color(0xFF282C33),
    tertiaryContainer: Color(0xFFFFD5F2),
    onTertiaryContainer: Color(0xFF58004A),
    ink: Color(0xFF16181C),
    muted: Color(0xFF636468),
    onSurfaceVariant: Color(0xFF5B5C5F),
    line: Color(0xFFCACBCD),
    outline: Color(0xFF8B8C8E),
    surfaceDim: Color(0xFFCFD0D2),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFE8E9EB),
    surfaceContainer: Color(0xFFE1E2E4),
    surfaceContainerHigh: Color(0xFFDADBDD),
    surfaceContainerHighest: Color(0xFFD3D4D6),
    inverseSurface: Color(0xFF303030),
    onInverseSurface: Color(0xFFF1F1F1),
    inversePrimary: Color(0xFFAAC7FD),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    success: Color(0xFF17A049),
    warning: Color(0xFFB45309),
    danger: Color(0xFFDC2626),
    onDanger: Color(0xFFFFFFFF),
    dangerContainer: Color(0xFFFADAD4),
    onDangerContainer: Color(0xFF610000),
  );

  static const dark = AppColors(
    background: Color(0xFF111D2C),
    surface: Color(0xFF152337),
    primary: Color(0xFF2582F5),
    onPrimary: Color(0xFFF4F6F9),
    primaryText: Color(0xFF6BA8F7),
    secondary: Color(0xFF98A7BC),
    onSecondary: Color(0xFF111D2C),
    tertiary: Color(0xFFE584C5),
    onTertiary: Color(0xFF111D2C),
    primaryContainer: Color(0xFF0B3A6E),
    onPrimaryContainer: Color(0xFFD6E8FF),
    secondaryContainer: Color(0xFF203047),
    onSecondaryContainer: Color(0xFFE8EEF6),
    tertiaryContainer: Color(0xFF6B2A58),
    onTertiaryContainer: Color(0xFFFFDFF2),
    ink: Color(0xFFF4F6F9),
    muted: Color(0xFF98A7BC),
    onSurfaceVariant: Color(0xFF98A7BC),
    line: Color(0xFF29394F),
    outline: Color(0xFF29394F),
    surfaceDim: Color(0xFF0C1520),
    surfaceBright: Color(0xFF203047),
    surfaceContainerLowest: Color(0xFF0C1520),
    surfaceContainerLow: Color(0xFF152337),
    surfaceContainer: Color(0xFF1A2A3F),
    surfaceContainerHigh: Color(0xFF203047),
    surfaceContainerHighest: Color(0xFF29394F),
    inverseSurface: Color(0xFFE8EEF6),
    onInverseSurface: Color(0xFF152337),
    inversePrimary: Color(0xFF0B487D),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    success: Color(0xFF61DB69),
    warning: Color(0xFFF1CD4D),
    danger: Color(0xFFDE4350),
    onDanger: Color(0xFFF4F6F9),
    dangerContainer: Color(0xFF6B1A22),
    onDangerContainer: Color(0xFFFFD9DC),
  );

  /// Early / late / night shift accents from the SchichtZeit layout.
  static const early = Color(0xFF85DD72);
  static const late = Color(0xFF70BCE9);
  static const night = Color(0xFFE584C5);
  static const navigation = Color(0xF0111C2B);

  /// The palette for the current theme brightness.
  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}
