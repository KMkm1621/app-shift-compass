import 'package:flutter/widgets.dart';

/// An app's typeface: a function that styles text in it, as the Google Fonts
/// tear-offs do (`GoogleFonts.inter`), or a family the app bundles
/// (`AuTypefaces.family('Brand Sans')`).
typedef AuTypeface = TextStyle Function({TextStyle? textStyle});

/// The app's own faces: [display] for headlines, [text] for every other word.
/// Either may be null (the other one is used, else the kit's own).
@immutable
class AuTypefaces {
  const AuTypefaces({this.display, this.text});
  final AuTypeface? display, text;

  /// A family the app bundles, by name.
  static AuTypeface family(String name) =>
      ({TextStyle? textStyle}) =>
          (textStyle ?? const TextStyle()).copyWith(fontFamily: name);
}

/// The kit's three faces, bundled as the variable fonts the HTML kit serves
/// (`../fonts/*.woff2` converted by tool/woff2ttf.mjs, OFL 1.1): Inter
/// (`--au-text`, every body word), Fraunces (`serif` headlines) and Space
/// Grotesk (`grotesk` headlines). The CSS weight is set on the `wght` axis, as
/// Chrome draws a variable font (no synthetic bold, any weight such as 650).
abstract final class AuFonts {
  static const package = 'auth_kit';
  static const inter = 'AuInter',
      fraunces = 'AuFraunces',
      grotesk = 'AuSpaceGrotesk';

  /// An app's own faces replace the kit's: display for headlines, text for
  /// everything else (`opts.fonts` in engine.js). Set by AppSignIn ([use]).
  static AuTypeface? displayFace, textFace;

  /// Uses the app's faces (null: the kit's own).
  static void use(AuTypefaces? t) {
    displayFace = t?.display ?? t?.text;
    textFace = t?.text ?? t?.display;
  }

  /// A face for a CSS `font-family` token: `sans` · `serif` · `grotesk` (the
  /// headline type axis), or `text` (Inter).
  static TextStyle face(
    String type, {
    required double size,
    double weight = 400,
    Color? color,
    double? height,
    double ls = 0,
    List<FontFeature>? features,
    FontStyle? style,
    TextDecoration? decoration,
    Color? decorationColor,
  }) {
    assert(ls.abs() <= 1, 'ls is CSS letter-spacing in em');
    final own = type == 'text' || type == 'sans' ? textFace : displayFace;
    // Chrome turns optional ligatures off in letter-spaced text (CSS Text 3).
    if (ls != 0) features = [...?features, const FontFeature.disable('liga')];
    if (own != null) {
      // the app's face: its real weights (no variable axis to set)
      return own(
        textStyle: TextStyle(
          fontSize: size,
          fontWeight: _real(weight),
          fontStyle: style,
          color: color,
          height: height,
          letterSpacing: ls * size,
          leadingDistribution: TextLeadingDistribution.even,
          fontFeatures: features,
          decoration: decoration,
          decorationColor: decorationColor,
        ),
      );
    }
    final family = switch (type) {
      'serif' => fraunces,
      'grotesk' => grotesk,
      _ => inter,
    };
    return TextStyle(
      fontFamily: family,
      package: package,
      fontSize: size,
      fontWeight: _nearest(weight),
      fontStyle: style,
      color: color,
      height: height,
      letterSpacing: ls * size,
      leadingDistribution: TextLeadingDistribution.even,
      fontFeatures: features,
      // Chrome's `font-optical-sizing: auto`: Fraunces's `opsz` follows the size in px (9 … 144);
      // without it Flutter draws the wide 9 pt cut and serif headlines wrap early
      fontVariations: [
        FontVariation('wght', weight),
        if (family == fraunces)
          FontVariation('opsz', size.clamp(9, 144).toDouble()),
      ],
      decoration: decoration,
      decorationColor: decorationColor,
    );
  }

  /// Inter (`var(--au-text)`).
  static TextStyle text({
    required double size,
    double weight = 400,
    Color? color,
    double? height,
    double ls = 0,
    List<FontFeature>? features,
    TextDecoration? decoration,
    Color? decorationColor,
  }) => face(
    'text',
    size: size,
    weight: weight,
    color: color,
    height: height,
    ls: ls,
    features: features,
    decoration: decoration,
    decorationColor: decorationColor,
  );

  /// The headline face of a design's `type` axis (`var(--au-display)`).
  static TextStyle display(
    String type, {
    required double size,
    double weight = 400,
    Color? color,
    double? height,
    double ls = 0,
    List<FontFeature>? features,
  }) => face(
    type,
    size: size,
    weight: weight,
    color: color,
    height: height,
    ls: ls,
    features: features,
  );

  /// `font-variant-numeric: tabular-nums`.
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  /// The clean family's Inter alternates (`font-feature-settings: "cv11", "ss01", "ss03"`).
  static const List<FontFeature> clean = [
    FontFeature('cv11'),
    FontFeature('ss01'),
    FontFeature('ss03'),
  ];

  // The fonts are declared once (weight 400); the weight is on the axis. Asking
  // the engine for a heavier FontWeight than the file would fake-bold it, so
  // the style keeps the nearest declared weight only for semantics.
  static FontWeight _nearest(double w) => FontWeight.w400;

  /// The CSS weight as a real weight, for an app's face (which has its weights as files).
  static FontWeight _real(double w) =>
      FontWeight.values[((w / 100).round() - 1).clamp(0, 8)];
}
